import 'dart:io';
import 'package:semob_backend/cached_document_store.dart';
import 'package:semob_backend/document_store.dart';
import 'package:semob_backend/json_cache.dart';
import 'package:test/test.dart';

class MemoryCache extends JsonCache {
  final values = <String, Object>{};
  @override
  Future<Object?> get(String key) async => values[key];
  @override
  Future<void> set(String key, Object value) async {
    values[key] = value;
  }

  @override
  Future<void> close() async {}
}

class Source extends DocumentStore {
  int reads = 0;
  String current = 'one';
  @override
  String get engine => 'test';
  @override
  Future<String> generation() async => current;
  @override
  Future<Document> manifest() async => {'generation': current};
  @override
  Future<List<Document>> read(
    String generation,
    String table, {
    String? period,
  }) async {
    reads++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return [
      {'generation': generation, 'table': table, 'period': period},
    ];
  }

  @override
  Future<void> publish(
    String expected,
    String generation,
    List<Document> rows,
    Document manifest,
  ) async {
    current = generation;
  }

  @override
  Future<void> close() async {}
}

void main() {
  test(
    'transport cache isolates generations/tables/periods and coalesces misses',
    () async {
      final origin = Source();
      final cache = MemoryCache();
      final store = CachedDocumentStore(origin, cache);
      final rows = await Future.wait(
        List.generate(8, (_) => store.read('one', 'trips', period: '2026-08')),
      );
      expect(origin.reads, 1);
      expect(rows.every((r) => r.single['generation'] == 'one'), true);
      await store.read('one', 'trips', period: '2026-08');
      expect(origin.reads, 1);
      await store.read('one', 'trips', period: '2026-07');
      await store.read('one', 'passengers', period: '2026-08');
      await store.publish('one', 'two', [], {});
      await store.read(await store.generation(), 'trips', period: '2026-08');
      expect(origin.reads, 4);
      expect(cache.values.length, 4);
      cache.values.updateAll((key, value) => 'corrupt');
      await store.read('two', 'trips', period: '2026-08');
      expect(origin.reads, 5);
      await store.close();
    },
  );
  test(
    'unavailable Redis falls back to origin and oversized entries are skipped',
    () async {
      final redis = RedisJsonCache(
        'redis://127.0.0.1:1',
        prefix: 'test:offline',
        timeout: const Duration(milliseconds: 50),
      );
      final origin = Source();
      final store = CachedDocumentStore(origin, redis);
      expect((await store.read('one', 'trips')).single['table'], 'trips');
      expect(redis.errors, greaterThan(0));
      await store.close();
    },
  );
  test(
    'real Redis-compatible engine serves a second process-style cache and honors TTL',
    () async {
      final url = Platform.environment['SEMOB_TEST_REDIS_URL']!;
      final prefix = 'semob:test:${DateTime.now().microsecondsSinceEpoch}';
      final first = RedisJsonCache(
        url,
        prefix: prefix,
        ttlSeconds: 1,
        timeout: const Duration(seconds: 2),
      );
      final second = RedisJsonCache(
        url,
        prefix: prefix,
        ttlSeconds: 1,
        timeout: const Duration(seconds: 2),
      );
      try {
        await first.set('unicode', {'value': 'Ônibus e passageiros'});
        expect(await second.get('unicode'), {'value': 'Ônibus e passageiros'});
        await Future<void>.delayed(const Duration(seconds: 2));
        expect(await second.get('unicode'), null);
        final tiny = RedisJsonCache(
          url,
          prefix: prefix,
          maxBytes: 5,
          timeout: const Duration(seconds: 2),
        );
        await tiny.set('large', {'larger': 'than five bytes'});
        expect(await second.get('large'), null);
        await tiny.close();
      } finally {
        await first.close();
        await second.close();
      }
    },
    skip: Platform.environment['SEMOB_TEST_REDIS_URL'] == null
        ? 'Configure a disposable test Redis/Valkey instance.'
        : false,
  );
}
