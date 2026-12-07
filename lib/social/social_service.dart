import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'friend.dart';

/// Something the server or the network refused, in words fit to show.
class SocialException implements Exception {
  const SocialException(this.message, {this.unknownPlayer = false});

  final String message;

  /// The server does not know this device's token (for example the data was cleared).
  final bool unknownPlayer;

  @override
  String toString() => message;
}

/// Talks to the friends server. Swap this for another backend here.
abstract class SocialService {
  /// False when no server is set up, so the app hides the friends features.
  bool get configured;

  /// Creates the player for this device's secret [token], or renames them. Returns their friend code.
  Future<String> join(String token, String name);

  /// Saves streak, level and recent days of XP (yyyy-mm-dd to XP).
  Future<void> sync(String token, {required int streak, required int level, required Map<String, int> days});

  /// Adds a friend by their code, both ways. Returns their name.
  Future<String> addFriend(String token, String code);

  Future<void> removeFriend(String token, String code);

  /// You and your friends.
  Future<List<Friend>> circle(String token);
}

/// Used when no server is set up.
class NoSocialService implements SocialService {
  const NoSocialService();

  @override
  bool get configured => false;

  Never _off() => throw const SocialException('Friends are not set up.');

  @override
  Future<String> join(String token, String name) async => _off();

  @override
  Future<void> sync(String token, {required int streak, required int level, required Map<String, int> days}) async => _off();

  @override
  Future<String> addFriend(String token, String code) async => _off();

  @override
  Future<void> removeFriend(String token, String code) async => _off();

  @override
  Future<List<Friend>> circle(String token) async => _off();
}

/// Calls the moji_* functions of backend/schema.sql on a Supabase project (or any
/// PostgREST server) as RPC.
class SupabaseSocialService implements SocialService {
  SupabaseSocialService({required String url, required this.anonKey, http.Client? client})
      : _base = url.endsWith('/') ? url.substring(0, url.length - 1) : url,
        _client = client ?? http.Client();

  final String _base;
  final String anonKey;
  final http.Client _client;

  static const Duration timeout = Duration(seconds: 12);

  @override
  bool get configured => _base.isNotEmpty && anonKey.isNotEmpty;

  Future<dynamic> _rpc(String fn, Map<String, Object?> body) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_base/rest/v1/rpc/$fn'),
            headers: {
              'apikey': anonKey,
              'Authorization': 'Bearer $anonKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const SocialException('The server took too long to answer. Try again.');
    } catch (_) {
      throw const SocialException('Could not reach the server. Check your connection and try again.');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw _fail(response);
  }

  SocialException _fail(http.Response response) {
    String message = '';
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is Map<String, dynamic>) message = (json['message'] as String?) ?? '';
    } catch (_) {}
    if (message.contains('unknown player') || message.contains('bad token')) {
      return const SocialException('This device is not known to the server.', unknownPlayer: true);
    }
    const known = ['no player has that code', 'that is your own code', 'name must be 1 to 24 characters'];
    for (final text in known) {
      if (message.contains(text)) {
        return SocialException(text[0].toUpperCase() + text.substring(1) + '.');
      }
    }
    return SocialException('The server said no (${response.statusCode}). Try again later.');
  }

  @override
  Future<String> join(String token, String name) async =>
      (await _rpc('moji_join', {'p_token': token, 'p_name': name})) as String;

  @override
  Future<void> sync(String token, {required int streak, required int level, required Map<String, int> days}) async {
    await _rpc('moji_sync', {'p_token': token, 'p_streak': streak, 'p_level': level, 'p_days': days});
  }

  @override
  Future<String> addFriend(String token, String code) async =>
      (await _rpc('moji_add_friend', {'p_token': token, 'p_code': code})) as String;

  @override
  Future<void> removeFriend(String token, String code) async {
    await _rpc('moji_remove_friend', {'p_token': token, 'p_code': code});
  }

  @override
  Future<List<Friend>> circle(String token) async {
    final json = await _rpc('moji_circle', {'p_token': token});
    return [for (final item in (json as List<dynamic>)) Friend.fromJson(item as Map<String, dynamic>)];
  }
}
