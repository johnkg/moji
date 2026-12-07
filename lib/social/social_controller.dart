import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/stats.dart';
import 'friend.dart';
import 'social_service.dart';

/// What is kept on this device about being on the friends server.
class SocialSaved {
  const SocialSaved({required this.token, required this.name, required this.code});

  /// A random secret that proves this device is this player. Never shown, never shared.
  final String token;
  final String name;
  final String code;
}

abstract class SocialStore {
  Future<SocialSaved?> load();
  Future<void> save(SocialSaved saved);
}

class SharedPrefsSocialStore implements SocialStore {
  static const String _key = 'social_v1';

  @override
  Future<SocialSaved?> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return SocialSaved(token: json['t'] as String, name: json['n'] as String, code: json['c'] as String);
  }

  @override
  Future<void> save(SocialSaved saved) async {
    await (await SharedPreferences.getInstance())
        .setString(_key, jsonEncode({'t': saved.token, 'n': saved.name, 'c': saved.code}));
  }
}

/// Your place among friends: joining, adding friends, and keeping your numbers up to date.
class SocialController extends ChangeNotifier {
  SocialController({
    required this.service,
    required this.store,
    required this.stats,
    this.clock = DateTime.now,
    this.syncDelay = const Duration(seconds: 8),
  });

  final SocialService service;
  final SocialStore store;

  /// The learner's current stats, read each time something is sent.
  final Stats Function() stats;
  final DateTime Function() clock;

  /// How long to wait after a change before sending, so a burst is one request.
  final Duration syncDelay;

  SocialSaved? _saved;
  List<Friend> _circle = const [];
  bool _busy = false;
  String? _error;
  Timer? _timer;

  bool get configured => service.configured;
  bool get joined => _saved != null;
  String? get name => _saved?.name;
  String? get code => _saved?.code;
  bool get busy => _busy;

  /// The last problem, in words to show, or null.
  String? get error => _error;

  /// You and your friends, in ranking order for this week.
  List<Friend> get ranked => ranking(_circle, clock());

  List<Friend> get friends => _circle.where((f) => !f.me).toList();
  Friend? get me {
    for (final f in _circle) {
      if (f.me) return f;
    }
    return null;
  }

  /// Your place this week, or null before the first refresh.
  int? get place {
    final sorted = ranked;
    final all = ranks(sorted, clock());
    for (var i = 0; i < sorted.length; i++) {
      if (sorted[i].me) return all[i];
    }
    return null;
  }

  Future<void> load() async {
    if (!configured) return;
    _saved = await store.load();
    notifyListeners();
  }

  static String newToken() {
    final random = Random.secure();
    return base64UrlEncode([for (var i = 0; i < 32; i++) random.nextInt(256)]);
  }

  Map<String, int> _days() {
    final now = clock();
    return {
      for (final e in stats().lastDays(14, now))
        if (e.value > 0) Stats.dayKey(e.key): e.value,
    };
  }

  Future<T?> _run<T>(Future<T> Function() job) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      return await job();
    } on SocialException catch (e) {
      _error = e.message;
      return null;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _push(SocialSaved saved) async {
    final s = stats();
    await service.sync(saved.token, streak: s.currentStreak(clock()), level: s.level, days: _days());
  }

  /// Picks a name and joins. Safe to call again to rename.
  Future<bool> join(String name) async {
    final clean = name.trim();
    if (clean.isEmpty || clean.length > 24) {
      _error = 'Pick a name of 1 to 24 characters.';
      notifyListeners();
      return false;
    }
    final result = await _run(() async {
      final token = _saved?.token ?? newToken();
      final code = await service.join(token, clean);
      final saved = SocialSaved(token: token, name: clean, code: code);
      await store.save(saved);
      _saved = saved;
      await _push(saved);
      _circle = await service.circle(token);
      return true;
    });
    return result ?? false;
  }

  /// Sends your numbers and fetches your friends'.
  Future<void> refresh() async {
    final saved = _saved;
    if (saved == null) return;
    await _run(() async {
      try {
        await _push(saved);
        _circle = await service.circle(saved.token);
      } on SocialException catch (e) {
        if (!e.unknownPlayer) rethrow;
        // The server lost us (or the data was cleared): join again under the same name.
        final code = await service.join(saved.token, saved.name);
        _saved = SocialSaved(token: saved.token, name: saved.name, code: code);
        await store.save(_saved!);
        await _push(_saved!);
        _circle = await service.circle(saved.token);
      }
    });
  }

  /// Adds a friend by code. Returns their name, or null with [error] set.
  Future<String?> addFriend(String code) async {
    final saved = _saved;
    if (saved == null) return null;
    final clean = code.trim();
    if (clean.isEmpty) {
      _error = 'Type your friend\'s code first.';
      notifyListeners();
      return null;
    }
    return _run(() async {
      final name = await service.addFriend(saved.token, clean);
      _circle = await service.circle(saved.token);
      return name;
    });
  }

  Future<void> removeFriend(String code) async {
    final saved = _saved;
    if (saved == null) return;
    await _run(() async {
      await service.removeFriend(saved.token, code);
      _circle = await service.circle(saved.token);
    });
  }

  /// Sends your numbers soon, once things have gone quiet. Does nothing before joining.
  void scheduleSync() {
    if (_saved == null) return;
    _timer?.cancel();
    _timer = Timer(syncDelay, () async {
      final saved = _saved;
      if (saved == null) return;
      try {
        await _push(saved);
      } catch (_) {
        // Quiet in the background. The next refresh tries again.
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
