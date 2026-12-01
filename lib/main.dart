import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/apps_store.dart';
import 'core/settings.dart';
import 'core/system_channel.dart';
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
  final store = AppsStore()..refresh();

  // Pressing the Home button while the launcher is open returns to the home screen.
  SystemChannel.onHome(() => navigatorKey.currentState?.popUntil((r) => r.isFirst));

  runApp(PulseLauncher(settings: settings, store: store));
}

class PulseLauncher extends StatelessWidget {
  const PulseLauncher({super.key, required this.settings, required this.store});

  final LauncherSettings settings;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Pulse',
        theme: Hud.theme(settings.accent),
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: HomeScreen(settings: settings, store: store),
      ),
    );
  }
}
