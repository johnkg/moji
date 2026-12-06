import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/widgets/day_rollover.dart';

// Run from the project root: flutter test

void main() {
  Future<int> pumpWith(WidgetTester tester, DateTime Function() clock) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: DayRollover(onNewDay: () => calls++, clock: clock, child: const Text('home')),
      ),
    );
    return calls;
  }

  testWidgets('redraws once when midnight passes while the app is open', (tester) async {
    var now = DateTime(2026, 12, 7, 23, 59, 30);
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
      home: DayRollover(onNewDay: () => calls++, clock: () => now, child: const Text('home')),
    ));

    await tester.pump(const Duration(seconds: 20));
    expect(calls, 0, reason: 'still the same day');

    now = DateTime(2026, 12, 8, 0, 0, 5);
    await tester.pump(const Duration(seconds: 20));
    expect(calls, 1);

    // And again the following midnight.
    now = DateTime(2026, 12, 9, 0, 0, 5);
    await tester.pump(const Duration(days: 1));
    expect(calls, 2);
  });

  testWidgets('redraws when the app returns to the front on a new day', (tester) async {
    var now = DateTime(2026, 12, 7, 22);
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
      home: DayRollover(onNewDay: () => calls++, clock: () => now, child: const Text('home')),
    ));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(calls, 0, reason: 'same day: nothing to refresh');

    now = DateTime(2026, 12, 8, 7);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(calls, 1);
  });

  testWidgets('stops listening when the screen goes away', (tester) async {
    final now = DateTime(2026, 12, 7, 23, 59);
    expect(await pumpWith(tester, () => now), 0);
    await tester.pumpWidget(const SizedBox());
    // No pending timer is left behind (the test would fail on one).
    await tester.pump(const Duration(days: 1));
  });
}
