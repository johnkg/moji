import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/widgets/icon_label.dart';
import 'package:moji/widgets/xp_bars.dart';

void main() {
  // Monday 2026-12-07 to Sunday 2026-12-13.
  final days = [for (var i = 0; i < 7; i++) MapEntry(DateTime(2026, 12, 7 + i), i == 1 ? 30 : (i == 2 ? 10 : 0))];

  testWidgets('goal days get a tick as well as a colour, and each bar reads aloud', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: XpBars(days: days, goal: 20))));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.bySemanticsLabel('Tuesday: 30 XP, goal reached'), findsOneWidget);
    expect(find.bySemanticsLabel('Wednesday: 10 XP'), findsOneWidget);
    expect(find.bySemanticsLabel('40 XP over 7 days, goal reached on 1.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('streak text uses a vector icon, not an emoji', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (c) => IconLabel.streak(c, '3-day streak'))),
    ));
    expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
    expect(find.textContaining('3-day streak', findRichText: true), findsOneWidget);
    expect(find.textContaining('🔥', findRichText: true), findsNothing);
  });
}
