import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moji/models/stats.dart';
import 'package:moji/screens/friends_screen.dart';
import 'package:moji/social/friend.dart';
import 'package:moji/social/social_controller.dart';
import 'package:moji/social/social_service.dart';

// Wednesday 2026-12-09.
final DateTime now = DateTime(2026, 12, 9, 10);

Friend person(String name, Map<String, int> days, {int streak = 0, bool me = false}) =>
    Friend(code: name.toUpperCase(), name: name, streak: streak, level: 2, me: me, days: days);

String key(int dayOfMonth) => Stats.dayKey(DateTime(2026, 12, dayOfMonth));

class FakeService implements SocialService {
  @override
  bool get configured => true;
  String? joinedToken;
  String? joinedName;
  int syncs = 0;
  bool forgetMe = false;
  List<Friend> circleResult = [];
  final removed = <String>[];

  @override
  Future<String> join(String token, String name) async {
    joinedToken = token;
    joinedName = name;
    forgetMe = false;
    return 'ABCD2345';
  }

  @override
  Future<void> sync(String token, {required int streak, required int level, required Map<String, int> days}) async {
    if (forgetMe) throw const SocialException('gone', unknownPlayer: true);
    syncs++;
  }

  @override
  Future<String> addFriend(String token, String code) async {
    if (code == 'BAD') throw const SocialException('No player has that code.');
    circleResult = [...circleResult, person('Yuki', {key(9): 20})];
    return 'Yuki';
  }

  @override
  Future<void> removeFriend(String token, String code) async {
    removed.add(code);
    circleResult = circleResult.where((f) => f.code != code).toList();
  }

  @override
  Future<List<Friend>> circle(String token) async => circleResult;
}

class MemorySocialStore implements SocialStore {
  SocialSaved? saved;
  @override
  Future<SocialSaved?> load() async => saved;
  @override
  Future<void> save(SocialSaved value) async => saved = value;
}

SocialController controller(FakeService service, {MemorySocialStore? store, Duration delay = const Duration(seconds: 8)}) =>
    SocialController(
      service: service,
      store: store ?? MemorySocialStore(),
      stats: () => const Stats(xp: 120),
      clock: () => now,
      syncDelay: delay,
    );

void main() {
  group('ranking', () {
    test('the week starts on Monday and ignores earlier days', () {
      final f = person('A', {key(6): 99, key(7): 10, key(9): 5});
      expect(weekStart(now), DateTime(2026, 12, 7));
      expect(weekXp(f, now), 15);
    });

    test('orders by XP, then streak, then name; ties share a place', () {
      final a = person('Ann', {key(8): 30}, streak: 1);
      final b = person('Bob', {key(8): 30}, streak: 5);
      final c = person('Cy', {key(8): 50});
      final d = person('Di', {key(8): 30}, streak: 5);
      final sorted = ranking([a, b, c, d], now);
      expect(sorted.map((f) => f.name), ['Cy', 'Bob', 'Di', 'Ann']);
      expect(ranks(sorted, now), [1, 2, 2, 2]);
    });

    test('together streak counts days both studied, alive until today is missed', () {
      final me = person('Me', {key(9): 5, key(8): 5, key(7): 5, key(6): 5}, me: true);
      final other = person('Yu', {key(8): 5, key(7): 5, key(5): 5});
      expect(togetherStreak(me, other, now), 2); // today not shared yet, run to yesterday
      final both = person('Yu', {key(9): 5, key(8): 5, key(7): 5});
      expect(togetherStreak(me, both, now), 3);
      expect(togetherStreak(me, person('Nobody', {}), now), 0);
    });
  });

  group('controller', () {
    test('join validates the name, saves the device, and pulls the circle', () async {
      final service = FakeService()..circleResult = [person('Me', {key(9): 10}, me: true)];
      final store = MemorySocialStore();
      final c = controller(service, store: store);
      expect(await c.join('   '), isFalse);
      expect(c.error, isNotNull);
      expect(await c.join(' Mia '), isTrue);
      expect(c.joined, isTrue);
      expect(c.code, 'ABCD2345');
      expect(service.joinedName, 'Mia');
      expect(store.saved!.token, service.joinedToken);
      expect(service.joinedToken!.length, greaterThan(20));
      expect(c.place, 1);
      // A new controller on the same store is still joined.
      final again = controller(service, store: store);
      await again.load();
      expect(again.joined, isTrue);
    });

    test('adds and removes friends, and shows a refusal in words', () async {
      final service = FakeService()..circleResult = [person('Me', {key(9): 10}, me: true)];
      final c = controller(service);
      await c.join('Me');
      expect(await c.addFriend('BAD'), isNull);
      expect(c.error, 'No player has that code.');
      expect(await c.addFriend('YUKI'), 'Yuki');
      expect(c.error, isNull);
      expect(c.friends.map((f) => f.name), ['Yuki']);
      expect(c.place, 2);
      await c.removeFriend('YUKI');
      expect(c.friends, isEmpty);
    });

    test('rejoins under the same name when the server forgot this device', () async {
      final service = FakeService()..circleResult = [person('Me', {}, me: true)];
      final c = controller(service);
      await c.join('Me');
      final token = service.joinedToken;
      service.forgetMe = true;
      await c.refresh();
      expect(c.error, isNull);
      expect(service.joinedToken, token);
      expect(c.joined, isTrue);
    });

    test('a burst of changes is one sync, and nothing is sent before joining', () async {
      final service = FakeService()..circleResult = [person('Me', {}, me: true)];
      final c = controller(service, delay: const Duration(milliseconds: 20));
      c.scheduleSync();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(service.syncs, 0);
      await c.join('Me');
      final before = service.syncs;
      c.scheduleSync();
      c.scheduleSync();
      c.scheduleSync();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(service.syncs, before + 1);
      c.dispose();
    });
  });

  group('SupabaseSocialService', () {
    test('posts to the rpc with the key and reads the answer', () async {
      late http.Request seen;
      final client = MockClient((request) async {
        seen = request;
        return http.Response(jsonEncode('ABCD2345'), 200, headers: {'content-type': 'application/json'});
      });
      final s = SupabaseSocialService(url: 'https://x.example/', anonKey: 'key', client: client);
      expect(s.configured, isTrue);
      expect(await s.join('tok', 'Mia'), 'ABCD2345');
      expect(seen.url.toString(), 'https://x.example/rest/v1/rpc/moji_join');
      expect(seen.headers['apikey'], 'key');
      expect(jsonDecode(seen.body), {'p_token': 'tok', 'p_name': 'Mia'});
    });

    test('parses the circle', () async {
      final client = MockClient((_) async => http.Response(
            jsonEncode([
              {'code': 'A', 'name': 'Mia', 'streak': 3, 'level': 4, 'me': true, 'days': {'2026-12-09': 12}},
              {'code': 'B', 'name': 'Yu', 'streak': 0, 'level': 1, 'me': false, 'days': {}},
            ]),
            200,
          ));
      final s = SupabaseSocialService(url: 'https://x.example', anonKey: 'key', client: client);
      final circle = await s.circle('tok');
      expect(circle.first.me, isTrue);
      expect(circle.first.xpOn(now), 12);
      expect(circle.last.name, 'Yu');
    });

    test('maps server and network failures to friendly errors', () async {
      Future<SocialException> failWith(MockClient client, Future<void> Function(SupabaseSocialService) call) async {
        try {
          await call(SupabaseSocialService(url: 'https://x.example', anonKey: 'k', client: client));
        } on SocialException catch (e) {
          return e;
        }
        fail('expected a SocialException');
      }

      final unknown = await failWith(
        MockClient((_) async => http.Response(jsonEncode({'message': 'unknown player'}), 400)),
        (s) => s.sync('t', streak: 1, level: 1, days: {}),
      );
      expect(unknown.unknownPlayer, isTrue);

      final noCode = await failWith(
        MockClient((_) async => http.Response(jsonEncode({'message': 'no player has that code'}), 400)),
        (s) => s.addFriend('t', 'X'),
      );
      expect(noCode.message, 'No player has that code.');

      final offline = await failWith(
        MockClient((_) async => throw http.ClientException('offline')),
        (s) => s.removeFriend('t', 'X'),
      );
      expect(offline.message, contains('Could not reach'));

      final odd = await failWith(
        MockClient((_) async => http.Response('<html>', 502)),
        (s) => s.removeFriend('t', 'X'),
      );
      expect(odd.message, contains('502'));
    });

    test('is not configured without a url or key', () {
      expect(SupabaseSocialService(url: '', anonKey: '').configured, isFalse);
      expect(const NoSocialService().configured, isFalse);
    });
  });

  group('FriendsScreen', () {
    testWidgets('join, share a code, add a friend and see the ranking', (tester) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final service = FakeService()..circleResult = [person('Mia', {key(9): 10}, me: true)];
      final c = controller(service);
      await tester.pumpWidget(MaterialApp(home: FriendsScreen(social: c, clock: () => now)));
      expect(find.text('Study with friends'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Mia');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(find.text('ABCD2345'), findsOneWidget);
      expect(find.textContaining('Only you so far'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Their code'), 'BAD');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('No player has that code.'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Their code'), 'YUKI');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Yuki'), findsOneWidget);
      expect(find.text('Mia (you)'), findsOneWidget);
      expect(find.text('20 XP'), findsOneWidget);
      expect(find.textContaining('studied today'), findsOneWidget);
    });
  });
}
