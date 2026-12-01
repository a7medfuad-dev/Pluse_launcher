import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/apps_store.dart';
import '../core/settings.dart';
import '../core/theme.dart';

class HiddenAppsScreen extends StatelessWidget {
  const HiddenAppsScreen({super.key, required this.settings, required this.store});

  final LauncherSettings settings;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Scaffold(
      backgroundColor: skin.bg,
      appBar: AppBar(
        backgroundColor: skin.bg,
        surfaceTintColor: Colors.transparent,
        title: Text('التطبيقات المخفية', style: skin.t(20, weight: FontWeight.w500)),
      ),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final apps = settings.hidden.map(store.find).whereType<AppInfo>().toList();
          if (apps.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'ماكو تطبيقات مخفية. حتى تخفي تطبيق، اضغط عليه ضغطة مطوّلة واختار «إخفاء من الصفحات».',
                  textAlign: TextAlign.center,
                  style: skin.t(14, color: skin.dim),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: apps.length,
            separatorBuilder: (_, __) => Divider(color: skin.line, height: 1),
            itemBuilder: (context, i) {
              final a = apps[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Image.memory(a.icon, width: 40, height: 40, gaplessPlayback: true),
                title: Text(a.label, style: skin.t(15)),
                trailing: TextButton(
                  onPressed: () => settings.toggleHidden(a.package),
                  child: Text('إظهار', style: skin.t(14, color: skin.accent)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
