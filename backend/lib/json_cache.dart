import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:redis/redis.dart';

abstract class JsonCache {
  Future<Object?> get(String key);
  Future<void> set(String key, Object value);
  Future<void> close();
}

/// Disposable, bounded cache. Every failure is a miss, never an auth decision.
class RedisJsonCache implements JsonCache {
  RedisJsonCache(
    String url, {
    required this.prefix,
    this.timeout = const Duration(milliseconds: 250),
    this.ttlSeconds = 300,
    this.maxBytes = 524288,
  }) : uri = Uri.parse(url) {
    if (!['redis', 'rediss'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        !RegExp(r'^[a-zA-Z0-9:_-]{1,80}$').hasMatch(prefix) ||
        timeout.inMilliseconds < 10 ||
        ttlSeconds < 1 ||
        maxBytes < 1) {
      throw ArgumentError('Configuração de cache inválida.');
    }
  }
  final Uri uri;
  final String prefix;
  final Duration timeout;
  final int ttlSeconds, maxBytes;
  final _random = Random();
  RedisConnection? _connection;
  Future<Command>? _pending;
  DateTime _retryAfter = DateTime.fromMillisecondsSinceEpoch(0);
  bool _closed = false;
  int hits = 0, misses = 0, errors = 0;

  Future<Command> _connect() async {
    final connection = RedisConnection();
    _connection = connection;
    final command = await (uri.scheme == 'rediss'
        ? connection.connectSecure(uri.host, uri.hasPort ? uri.port : 6379)
        : connection.connect(uri.host, uri.hasPort ? uri.port : 6379));
    if (_closed || !identical(_connection, connection)) {
      await connection.close();
      throw StateError('Conexão de cache expirada.');
    }
    if (uri.userInfo.isNotEmpty) {
      final split = uri.userInfo.indexOf(':');
      final user = split < 0
          ? ''
          : Uri.decodeComponent(uri.userInfo.substring(0, split));
      final password = Uri.decodeComponent(
        split < 0 ? uri.userInfo : uri.userInfo.substring(split + 1),
      );
      await command.send_object(['AUTH', if (user.isNotEmpty) user, password]);
    }
    if (uri.path.isNotEmpty && uri.path != '/') {
      final database = int.parse(uri.path.substring(1));
      if (database < 0 || database > 15) {
        throw ArgumentError('Database Redis inválido.');
      }
      await command.send_object(['SELECT', database]);
    }
    return command;
  }

  Future<Object?> _send(List<Object> args) async {
    if (_closed || DateTime.now().isBefore(_retryAfter)) return null;
    try {
      return await (() async {
        final command = await (_pending ??= _connect());
        return command.send_object(args);
      })().timeout(timeout);
    } catch (_) {
      errors++;
      _retryAfter = DateTime.now().add(const Duration(seconds: 2));
      _pending = null;
      final connection = _connection;
      _connection = null;
      try {
        await connection?.close().timeout(timeout);
      } catch (_) {
        /* cache is optional */
      }
      return null;
    }
  }

  @override
  Future<Object?> get(String key) async {
    final value = await _send(['GET', '$prefix:$key']);
    if (value is String && utf8.encode(value).length <= maxBytes) {
      try {
        final decoded = jsonDecode(value);
        hits++;
        return decoded;
      } catch (_) {
        errors++;
      }
    }
    misses++;
    return null;
  }

  @override
  Future<void> set(String key, Object value) async {
    final encoded = jsonEncode(value);
    if (utf8.encode(encoded).length > maxBytes) return;
    final ttl = max(1, (ttlSeconds * (.9 + _random.nextDouble() * .2)).round());
    await _send(['SET', '$prefix:$key', encoded, 'EX', ttl]);
  }

  @override
  Future<void> close() async {
    _closed = true;
    try {
      await _connection?.close().timeout(timeout);
    } catch (_) {
      /* optional */
    }
    _connection = null;
    _pending = null;
  }
}
