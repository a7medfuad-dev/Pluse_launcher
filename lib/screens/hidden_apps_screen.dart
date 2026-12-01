import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/scope.dart';
import '../core/theme.dart';
import '../widgets/app_icon.dart';

class HiddenAppsScreen extends StatelessWidget {
  const HiddenAppsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final scope = LauncherScope.of(context);
    final st = scope.settings;
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final s = st.s;
        final apps = st.hidden.map(scope.store.find).whereType<AppInfo>().toList();
        return Scaffold(
          backgroundColor: skin.bg,
          appBar: AppBar(title: Text(s.hiddenApps, style: skin.t(20, weight: FontWeight.w500))),
          body: apps.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(s.noHidden, textAlign: TextAlign.center, style: skin.t(14, color: skin.dim)),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: apps.length,
                  separatorBuilder: (_, __) => Divider(color: skin.line, height: 1),
                  itemBuilder: (context, i) {
                    final a = apps[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: AppIconImage(package: a.package, size: 40),
                      title: Text(a.label, style: skin.t(15)),
                      trailing: TextButton(
                        onPressed: () => st.toggleHidden(a.package),
                        child: Text(s.show, style: skin.t(14, color: skin.accent)),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
