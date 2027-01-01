import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The light or dark theme. Both come from one seed so they stay a pair.
ThemeData buildTheme(Brightness brightness, {String language = 'ja'}) {
  return ThemeData(
    // The web stamping step registers Noto JP under Flutter's default
    // Roboto alias. Both subsets cover the full bundled character index.
    fontFamily: kIsWeb ? (language == 'zh' ? 'MojiSC' : 'Roboto') : null,
    fontFamilyFallback: kIsWeb && language == 'zh' ? const ['Roboto'] : null,
    colorSchemeSeed: const Color(0xff5947b7),
    scaffoldBackgroundColor: brightness == Brightness.light ? const Color(0xfff8f7fc) : const Color(0xff171620),
    cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.light ? Colors.white : const Color(0xff252333),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
                color: brightness == Brightness.light ? const Color(0xffe8e6f1) : const Color(0xff403d51)))),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(linearMinHeight: 7, borderRadius: BorderRadius.all(Radius.circular(8))),
    brightness: brightness,
    useMaterial3: true,
    // Buttons keep a 48 px tap target, also in a desktop browser, where
    // the adaptive defaults shrink them (compact density, no padding).
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

bool _dark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

/// Green for "right": text and icons, at least 4.5:1 on the surface in both themes.
Color successColor(BuildContext context) => _dark(context) ? Colors.green.shade300 : Colors.green.shade800;

/// A right answer's tile, with [onSuccessContainer] for the text on it.
Color successContainer(BuildContext context) => _dark(context) ? const Color(0xFF1F4D33) : const Color(0xFFB7E4C7);
Color onSuccessContainer(BuildContext context) => _dark(context) ? const Color(0xFFD8F5E3) : Colors.black87;

abstract class ThemeStore {
  Future<ThemeMode> load();
  Future<void> save(ThemeMode mode);
}

class SharedPrefsThemeStore implements ThemeStore {
  static const String _key = 'theme_v1';

  @override
  Future<ThemeMode> load() async {
    final name = (await SharedPreferences.getInstance()).getString(_key);
    return ThemeMode.values.firstWhere((m) => m.name == name, orElse: () => ThemeMode.system);
  }

  @override
  Future<void> save(ThemeMode mode) async {
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
  }
}

/// Which theme the learner chose: follow the device (the default), light, or dark.
class ThemeController extends ChangeNotifier {
  ThemeController({required this.store});

  final ThemeStore store;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    _mode = await store.load();
    notifyListeners();
  }

  Future<void> set(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await store.save(mode);
  }
}
