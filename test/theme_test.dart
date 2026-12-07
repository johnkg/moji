import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moji/app_state.dart';
import 'package:moji/screens/home_screen.dart';
import 'package:moji/theme/app_theme.dart';
import 'package:moji/widgets/icon_label.dart';

import 'test_helpers.dart';

class MemoryThemeStore implements ThemeStore {
  ThemeMode saved = ThemeMode.system;
  @override
  Future<ThemeMode> load() async => saved;
  @override
  Future<void> save(ThemeMode mode) async => saved = mode;
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('the choice is remembered and defaults to the device setting', () async {
    final store = MemoryThemeStore();
    final c = ThemeController(store: store);
    await c.load();
    expect(c.mode, ThemeMode.system);
    await c.set(ThemeMode.dark);
    expect(store.saved, ThemeMode.dark);
    final again = ThemeController(store: store);
    await again.load();
    expect(again.mode, ThemeMode.dark);
  });

  for (final brightness in Brightness.values) {
    testWidgets('right-answer colours stay readable in ${brightness.name} mode', (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(brightness),
        home: Builder(builder: (c) {
          captured = c;
          return const SizedBox();
        }),
      ));
      final surface = Theme.of(captured).colorScheme.surface;
      expect(_contrast(successColor(captured), surface), greaterThan(4.5));
      expect(_contrast(onSuccessContainer(captured), successContainer(captured)), greaterThan(4.5));
      expect(_contrast(streakColor(captured), surface), greaterThan(3));
      expect(_contrast(freezeColor(captured), surface), greaterThan(3));
    });
  }

  testWidgets('the appearance menu switches the theme', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final app = AppState(store: MemoryStore(), speaker: SilentSpeaker())
      ..theme = ThemeController(store: MemoryThemeStore())
      ..courses = readAllCourses()
      ..decks = readAllDecks();
    await tester.pumpWidget(ListenableBuilder(
      listenable: app.theme!,
      builder: (_, __) => MaterialApp(
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: app.theme!.mode,
        home: HomeScreen(app: app),
      ),
    ));
    await tester.pump();
    expect(Theme.of(tester.element(find.byType(HomeScreen))).brightness, Brightness.light);
    final menu = tester.widget<PopupMenuButton<ThemeMode>>(find.byType(PopupMenuButton<ThemeMode>));
    expect(menu.initialValue, ThemeMode.system);
    expect(menu.itemBuilder(tester.element(find.byType(HomeScreen))).length, 3);
    menu.onSelected!(ThemeMode.dark);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // the theme fades over 200 ms
    expect(Theme.of(tester.element(find.byType(HomeScreen))).brightness, Brightness.dark);
    expect(app.theme!.mode, ThemeMode.dark);
  });
}
