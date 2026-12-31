import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/models/character_parts.dart';
import 'package:moji/screens/character_index.dart';
import 'package:moji/screens/home_screen.dart';

import 'test_helpers.dart';

void main() {
  test('Index preserves every source card and excludes non-character decks', () {
    final decks = readAllDecks();
    final index = characterIndex(decks, 'zh');
    expect(index, hasLength(126));
    expect(index.values.where((cards) => cards.length == 2), hasLength(29));
    expect(index['本']!.keys.first, 'zh');
    expect(index.values.expand((cards) => cards.values), hasLength(155));
    for (final deck in decks.where((d) => ['ja_kanji', 'zh_hanzi'].contains(d.id))) {
      for (final card in deck.cards) {
        expect(index[card.front]![deck.lang], same(card));
      }
    }
  });

  test('Every note belongs to a bundled form and distinguishes radical from other parts', () {
    final index = characterIndex(readAllDecks(), 'ja');
    expect(characterParts.keys, unorderedEquals(index.keys));
    for (final parts in characterParts.values) {
      expect(parts.note.trim(), isNotEmpty);
      expect(parts.radical.runes, hasLength(1));
      expect(parts.matches(parts.radical, radicalsOnly: true), isTrue);
      if (parts.other != null) {
        expect(parts.matches(parts.other!, radicalsOnly: false), isTrue);
        expect(parts.matches(parts.other!, radicalsOnly: true), isFalse);
      }
    }
    expect(characterParts['見']!.matches('目', radicalsOnly: true), isFalse);
    expect(characterParts['見']!.matches('目', radicalsOnly: false), isTrue);
    expect(characterParts['看']!.radical, '目');
    expect(characterParts['他']!.radical, '亻');
    expect(characterParts['她']!.radical, '女');
    expect(characterParts['明']!.radical, '日');
    expect(characterParts['男']!.radical, '田');
    expect(characterParts['明']!.memory, isNotEmpty);
  });

  test('Each indexed form has references for every deck it appears in', () {
    final docs = File('docs/character-parts.md').readAsStringSync();
    final index = characterIndex(readAllDecks(), 'ja');
    for (final entry in index.entries) {
      final prefix = '[${entry.key}](https://';
      if (entry.value.containsKey('ja')) {
        expect(docs, anyOf(contains('${prefix}kanji.jitenon.jp/'),
            contains('${prefix}www.kanjipedia.jp/')), reason: entry.key);
      }
      if (entry.value.containsKey('zh')) {
        expect(docs, contains('${prefix}www.zdic.net/hans/${Uri.encodeComponent(entry.key)})'),
            reason: entry.key);
      }
    }
    expect(characterParts['川']!.matches('巛', radicalsOnly: true), isTrue);
    expect(characterParts['来']!.radical, '木');
    expect(characterParts['飲']!.radical, '食');
    expect(characterParts['饭']!.radical, '饣');
    expect(characterParts['听']!.matches('斤', radicalsOnly: true), isFalse);
    expect(characterParts['新']!.matches('斤', radicalsOnly: true), isTrue);
  });

  test('Frequent indexed forms have notes across unique course and deck prompts', () {
    final decks = readAllDecks();
    final fronts = {
      for (final deck in decks)
        for (final card in deck.cards) card.front,
      for (final course in readAllCourses())
        for (final unit in course.units)
          for (final item in unit.items) item.front,
    };
    final frequent = characterIndex(decks, 'ja').keys.where((form) =>
        fronts.where((text) => text.contains(form)).length >= 2);
    expect(frequent, containsAll(['我', '是', '学', '国', '中', '个', '点', '朋', '行', '谁', '六', '万', '九', '读']));
    expect(characterParts.keys, containsAll(frequent));
    expect(characterParts['中']!.radical, '丨');
    expect(characterParts['个']!.radical, '人');
    expect(characterParts['个']!.other, '丨');
    expect(characterParts['朋']!.radical, '月');
    expect(characterParts['点']!.radical, '灬');
    expect(characterParts['我']!.radical, '戈');
    expect(characterParts['国']!.radical, '囗');
    expect(characterParts['国']!.matches('口', radicalsOnly: true), isFalse);
    expect(characterParts['什']!.matches('十', radicalsOnly: true), isFalse);
  });

  test('Lookup follows the selected dictionary while visual parts stay searchable', () {
    final six = characterParts['六']!;
    for (final (lang, key, other) in [('ja', '八', '亠'), ('zh', '亠', '八')]) {
      expect(six.matches(key, radicalsOnly: true, scope: lang), isTrue);
      expect(six.matches(other, radicalsOnly: true, scope: lang), isFalse);
      expect(six.matches(other, radicalsOnly: false, scope: lang), isTrue);
      expect(six.matches(key, radicalsOnly: true, scope: 'both'), isTrue);
    }
    final nine = characterParts['九']!;
    for (final (lang, key, other) in [('ja', '乙', '丿'), ('zh', '丿', '乙')]) {
      expect(nine.matches(key, radicalsOnly: true, scope: lang), isTrue);
      expect(nine.matches(other, radicalsOnly: true, scope: lang), isFalse);
      expect(nine.matches(other, radicalsOnly: false, scope: lang), isTrue);
      expect(nine.matches(key, radicalsOnly: true, scope: 'both'), isTrue);
    }
    expect(characterParts['黑']!.matches('灬', radicalsOnly: true), isFalse);
    expect(characterParts['点']!.matches('灬', radicalsOnly: true), isTrue);
    final go = characterParts['行']!;
    expect(go.matches('彳', radicalsOnly: true, scope: 'ja'), isTrue);
    expect(go.matches('行', radicalsOnly: true, scope: 'ja'), isTrue);
    expect(characterParts['米']!.matches('木', radicalsOnly: true), isFalse);
  });

  for (final size in [const Size(360, 740), const Size(1280, 850)]) {
    testWidgets('Explore character index filters and compares at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
        ..courses = readAllCourses()
        ..decks = readAllDecks();
      final before = app.stats.toJson();
      await tester.pumpWidget(MaterialApp(home: HomeScreen(app: app)));
      Future<void> tap(String label) async {
        final target = find.text(label);
        if (target.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
        }
        await tester.tap(target.hitTestable());
        await tester.pumpAndSettle();
      }
      Future<void> query(String value) async {
        await tester.enterText(find.byType(TextField), value);
        await tester.pumpAndSettle();
      }

      await tap('Explore');
      await tap('Character guide');
      await tap('Index');
      expect(find.text('Matching forms: 126'), findsOneWidget);
      await tap('Kanji');
      expect(find.text('Matching forms: 60'), findsOneWidget);
      await tap('Hanzi');
      expect(find.text('Matching forms: 95'), findsOneWidget);
      await tap('Both');
      expect(find.text('Matching forms: 29'), findsOneWidget);
      await query('本');
      expect(find.text('Japanese · hon'), findsOneWidget);
      expect(find.text('Mandarin · běn'), findsOneWidget);
      expect(find.text('book, origin'), findsOneWidget);
      expect(find.text('(for books), root'), findsOneWidget);
      await query(' XUE ');
      expect(find.text('Japanese · gaku'), findsOneWidget);
      await query('車');
      expect(find.text('Matching forms: 0'), findsOneWidget);
      await tap('Kanji');
      expect(find.text('Japanese · kuruma'), findsOneWidget);
      await query('vehicle');
      expect(find.text('Japanese · kuruma'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Matching forms: 60'), findsOneWidget);
      await tap('Parts');
      expect(find.text('Matching forms: 60'), findsOneWidget);
      await tap('Hanzi');
      expect(find.text('Matching forms: 95'), findsOneWidget);
      await tap('Both');
      expect(find.text('Matching forms: 29'), findsOneWidget);
      await tap('All');
      expect(find.text('Matching forms: 126'), findsOneWidget);
      await query('欠');
      expect(find.text('飲'), findsOneWidget);
      expect(find.text('Dictionary radical · 食'), findsOneWidget);
      await query('斤');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await tap('Radicals only');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      expect(find.text('新'), findsOneWidget);
      await tap('Radicals only');
      await query('灬');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await tap('Radicals only');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      await tap('Both');
      await query('乙');
      expect(find.text('Japanese radical · 乙'), findsOneWidget);
      expect(find.text('Mandarin radical · 丿'), findsOneWidget);
      await tap('Kanji');
      await query('丿');
      expect(find.text('Matching forms: 0'), findsOneWidget);
      await tap('All');
      await tap('Radicals only');
      await query('八');
      await tap('Radicals only');
      await tap('Kanji');
      expect(find.text('Japanese radical · 八'), findsOneWidget);
      expect(find.text('Mandarin radical · 亠'), findsOneWidget);
      await tap('Hanzi');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      expect(find.text('Dictionary radical · 八'), findsOneWidget);
      await query('亠');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await tap('Both');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      await tap('All');
      await tap('Radicals only');
      await tap('丨');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await tap('Radicals only');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      expect(find.text('Dictionary radical · 丨'), findsOneWidget);
      await tap('Radicals only');
      await query('戈');
      expect(find.text('我'), findsOneWidget);
      await query('玉');
      expect(find.text('Japanese · kuni'), findsOneWidget);
      expect(find.text('Mandarin · guó'), findsOneWidget);
      expect(find.text('Dictionary radical · 囗'), findsOneWidget);
      await query('十');
      expect(find.text('Matching forms: 5'), findsOneWidget);
      await tap('Radicals only');
      expect(find.text('Matching forms: 4'), findsOneWidget);
      await tap('Radicals only');
      await query('目');
      expect(find.text('Matching forms: 3'), findsOneWidget);
      await tap('Radicals only');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await tap('Kanji');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      await query('雨');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await query('艹');
      expect(find.text('Dictionary radical · 艸'), findsOneWidget);
      await tap('Hanzi');
      await query('艸');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      await tap('All');
      await tap('Radicals only');
      await query('也');
      expect(find.text('Matching forms: 2'), findsOneWidget);
      expect(find.text('Dictionary radical · 亻'), findsOneWidget);
      await tap('Radicals only');
      expect(find.text('Matching forms: 0'), findsOneWidget);
      await query('亻');
      expect(find.text('Matching forms: 8'), findsOneWidget);
      await query('月');
      expect(find.text('Matching forms: 3'), findsOneWidget);
      expect(find.text('Dictionary radical · 月'), findsWidgets);
      await tap('Radicals only');
      expect(find.text('Matching forms: 4'), findsOneWidget);
      await tap('Hanzi');
      await tester.scrollUntilVisible(find.text('Other visible part · 月'), 130,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Other visible part · 月'), findsOneWidget);
      expect(find.textContaining('Memory tip · Picture the sun'), findsOneWidget);
      await tap('Index');
      expect(find.text('Matching forms: 95'), findsOneWidget);
      await tap('All');
      expect(find.text('Matching forms: 126'), findsOneWidget);
      await query('月');
      expect(find.text('Matching forms: 1'), findsOneWidget);
      expect(find.text('月'), findsWidgets);
      expect(app.stats.toJson(), before);
      expect(tester.takeException(), isNull);
    });
  }
}
