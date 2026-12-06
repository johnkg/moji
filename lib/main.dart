import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/home_screen.dart';
import 'services/progress_store.dart';
import 'services/speaker.dart';
import 'social/social_controller.dart';
import 'social/social_service.dart';
import 'speech/device_listener.dart';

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
  );
  late final Future<void> _loading = () {
    // The friends server is set when building: --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
    final service = SupabaseSocialService(url: _supabaseUrl, anonKey: _supabaseKey);
    if (service.configured) {
      _app.social = SocialController(service: service, store: SharedPrefsSocialStore(), stats: () => _app.stats);
    }
    return _app.load();
  }();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moji',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        // Buttons keep a 48 px tap target, also in a desktop browser, where
        // the adaptive defaults shrink them (compact density, no padding).
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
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
  static const double maxWidth = 640;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxWidth), child: child),
      ),
    );
  }
}
