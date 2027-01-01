import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/progress_store.dart';
import 'services/speaker.dart';
import 'social/social_controller.dart';
import 'social/social_service.dart';
import 'speech/device_listener.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MojiApp());
}

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

class MojiApp extends StatefulWidget {
  const MojiApp({super.key});

  @override
  State<MojiApp> createState() => _MojiAppState();
}

class _MojiAppState extends State<MojiApp> {
  late final AppState _app = AppState(
    store: SharedPrefsProgressStore(),
    speaker: RecordedSpeaker.standard(),
    listener: DeviceSpeechListener(),
  )..theme = ThemeController(store: SharedPrefsThemeStore());
  bool _welcome = false;
  late final Future<void> _loading = () async {
    // The friends server is set when building: --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
    final service = SupabaseSocialService(url: _supabaseUrl, anonKey: _supabaseKey);
    if (service.configured) {
      _app.social = SocialController(service: service, store: SharedPrefsSocialStore(), stats: () => _app.stats);
    }
    await Future.wait([_app.load(), _app.theme!.load()]);
    _welcome = !await SharedPrefsProgressStore.hasSavedStudy();
  }();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_app.theme!, _app]),
      builder: (context, _) => _materialApp(),
    );
  }

  Widget _materialApp() {
    return MaterialApp(
      title: 'Moji',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, language: _app.stats.lang),
      darkTheme: buildTheme(Brightness.dark, language: _app.stats.lang),
      themeMode: _app.theme!.mode,
      builder: (context, child) => _WidthLimit(child: child!),
      home: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load: ${snapshot.error}'),
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (_welcome) return WelcomeScreen(app: _app, onDone: () => setState(() => _welcome = false));
          return HomeScreen(app: _app);
        },
      ),
    );
  }
}

/// Keeps the app a readable column on wide screens instead of stretching it.
class _WidthLimit extends StatelessWidget {
  const _WidthLimit({required this.child});

  /// Wide enough for a tablet in portrait, narrow enough to read on a desktop.
  static const double maxWidth = 1080;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxWidth), child: child),
      ),
    );
  }
}
