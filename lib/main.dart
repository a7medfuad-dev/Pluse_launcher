import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/apps_store.dart';
import 'core/settings.dart';
import 'core/system_channel.dart';
import 'core/system_stats.dart';
import 'core/theme.dart';
import 'screens/home_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final settings = await LauncherSettings.load();
  final store = AppsStore(settings)..refresh();
  final stats = SystemStats();

  SystemChannel.listen(
    // Home button while the launcher is open: back to the first screen.
    onHome: () => navigatorKey.currentState?.popUntil((r) => r.isFirst),
    // An app was installed, removed or updated.
    onAppsChanged: store.refresh,
  );

  runApp(Launcher(settings: settings, store: store, stats: stats));
}

class Launcher extends StatelessWidget {
  const Launcher({
    super.key,
    required this.settings,
    required this.store,
    required this.stats,
  });

  final LauncherSettings settings;
  final AppsStore store;
  final SystemStats stats;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Pulse',
        theme: Skin.build(settings.skin, settings.accentIndex).toTheme(),
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: HomeScreen(settings: settings, store: store, stats: stats),
      ),
    );
  }
}
