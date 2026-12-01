import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/apps_store.dart';
import 'core/icon_cache.dart';
import 'core/scope.dart';
import 'core/settings.dart';
import 'core/system_channel.dart';
import 'core/system_stats.dart';
import 'core/theme.dart';
import 'screens/home_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final settings = await LauncherSettings.load();
  final icons = IconCache();
  final store = AppsStore(settings, icons)..refresh();
  final stats = SystemStats();

  SystemChannel.listen(
    // Home button while the launcher is open: back to the first screen.
    onHome: () => navigatorKey.currentState?.popUntil((r) => r.isFirst),
    // An app was installed, removed or updated.
    onAppsChanged: store.refresh,
  );

  runApp(Launcher(settings: settings, store: store, icons: icons, stats: stats));
}

class Launcher extends StatelessWidget {
  const Launcher({super.key, required this.settings, required this.store, required this.icons, required this.stats});

  final LauncherSettings settings;
  final AppsStore store;
  final IconCache icons;
  final SystemStats stats;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final skin = Skin.build(settings.skin, settings.accentIndex);
        final s = settings.s;
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'Pulse',
          theme: skin.toTheme(),
          themeAnimationDuration: const Duration(milliseconds: 250),
          builder: (context, child) => LauncherScope(
            settings: settings,
            store: store,
            icons: icons,
            stats: stats,
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: skin.overlay,
              child: Directionality(textDirection: s.dir, child: child!),
            ),
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
