import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'document_store.dart';
import 'json_cache.dart';

/// Only derived transport reads are cached. The current generation and all
/// writes always go to the authoritative store. User/session data never enters.
class CachedDocumentStore extends DocumentStore {
  CachedDocumentStore(this.source, this.cache);
  final DocumentStore source;
  final JsonCache cache;
  final _inflight = <String, Future<List<Document>>>{};
  @override
  String get engine => source.engine;
  @override
  Future<String> generation() => source.generation();
  @override
  Future<Document> manifest() => source.manifest();
  @override
  Future<bool> ready() => source.ready();
  String _key(String generation, String table, String? period) =>
      'transport:v1:${sha256.convert(utf8.encode(jsonEncode([generation, table, period])))}';

  @override
  Future<List<Document>> read(
    String generation,
    String table, {
    String? period,
  }) async {
    final key = _key(generation, table, period);
    // The caller already authenticated/authorized; results retain the exact
    // generation selected by DataService, even if a new import finishes now.
    final cached = await cache.get(key);
    if (cached is List && cached.every((value) => value is Map)) {
      return cached
          .map((value) => Map<String, dynamic>.from(value as Map))
          .toList();
    }
    // Bound bookkeeping; very high-cardinality workloads use the origin.
    if (_inflight.length >= 80) {
      return source.read(generation, table, period: period);
    }
    if (_inflight.containsKey(key)) return _inflight[key]!;
    final future = () async {
      final rows = await source.read(generation, table, period: period);
      await cache.set(key, rows);
      return rows;
    }();
    _inflight[key] = future;
    try {
      return await future;
    } finally {
      _inflight.remove(key);
    }
  }

  @override
  Future<Document?> filterOptions(String generation, String period) =>
      source.filterOptions(generation, period);
  @override
  Future<void> publish(
    String expected,
    String generation,
    List<Document> rows,
    Document manifest,
  ) => source.publish(expected, generation, rows, manifest);
  @override
  Future<void> close() async {
    await cache.close();
    await source.close();
  }
}
