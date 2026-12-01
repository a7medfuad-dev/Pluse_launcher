import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_info.dart';
import 'strings.dart';
import 'theme.dart';

const iconShapes = ['squircle', 'circle', 'rounded', 'teardrop', 'square'];

class LauncherSettings extends ChangeNotifier {
  LauncherSettings._(this._p);

  static const maxDock = 5;
  final SharedPreferences _p;

  static Future<LauncherSettings> load() async => LauncherSettings._(await SharedPreferences.getInstance());

  void _bool(String k, bool v) {
    _p.setBool(k, v);
    notifyListeners();
  }

  void _int(String k, int v) {
    _p.setInt(k, v);
    notifyListeners();
  }

  void _str(String k, String v) {
    _p.setString(k, v);
    notifyListeners();
  }

  List<String> _list(String k) => _p.getStringList(k) ?? const [];

  // ── Language ──
  Lang get lang => _p.getString('lang') == 'en' ? Lang.en : Lang.ar;
  set lang(Lang v) => _str('lang', v.name);
  S get s => S(lang);

  // ── Look ──
  SkinId get skin => SkinId.values.firstWhere((e) => e.name == _p.getString('skin'), orElse: () => SkinId.fiber);
  set skin(SkinId v) => _str('skin', v.name);

  int get accentIndex => _p.getInt('accent_${skin.name}') ?? Skin.defaultAccent(skin);
  set accentIndex(int v) => _int('accent_${skin.name}', v);

  bool get perPageAccent => _p.getBool('perPageAccent') ?? false;
  set perPageAccent(bool v) => _bool('perPageAccent', v);

  bool get contours => _p.getBool('contours') ?? true;
  set contours(bool v) => _bool('contours', v);

  String get iconShape => _p.getString('iconShape') ?? (skin == SkinId.glass ? 'circle' : 'squircle');
  set iconShape(String v) => _str('iconShape', v);

  bool get themedIcons => _p.getBool('themedIcons') ?? false;
  set themedIcons(bool v) => _bool('themedIcons', v);

  // ── Grid ──
  int get columns => _p.getInt('columns') ?? 4;
  set columns(int v) => _int('columns', v);

  int get rows => _p.getInt('rows') ?? 5;
  set rows(int v) => _int('rows', v);

  double get iconSize => _p.getDouble('iconSize') ?? 56;
  set iconSize(double v) {
    _p.setDouble('iconSize', v);
    notifyListeners();
  }

  bool get showLabels => _p.getBool('showLabels') ?? true;
  set showLabels(bool v) => _bool('showLabels', v);

  bool get showDock => _p.getBool('showDock') ?? true;
  set showDock(bool v) => _bool('showDock', v);

  bool get alphabetical => _p.getBool('alphabetical') ?? false;
  set alphabetical(bool v) => _bool('alphabetical', v);

  String get city => _p.getString('city') ?? 'ERBIL';

  // ── App lists ──
  List<String> get order => _list('order');
  List<String> get dock => _list('dock');
  bool get hasDock => _p.containsKey('dock');
  List<String> get hidden => _list('hidden');
  List<String> get fresh => _list('fresh');

  bool isHidden(String p) => hidden.contains(p);
  bool inDock(String p) => dock.contains(p);
  bool isFresh(String p) => fresh.contains(p);

  bool toggleDock(String p) {
    final d = [...dock];
    if (d.contains(p)) {
      d.remove(p);
    } else {
      if (d.length >= maxDock) return false;
      d.add(p);
    }
    _p.setStringList('dock', d);
    notifyListeners();
    return true;
  }

  void setDock(List<String> d) {
    _p.setStringList('dock', d.take(maxDock).toList());
    notifyListeners();
  }

  void toggleHidden(String p) {
    final h = [...hidden];
    h.contains(p) ? h.remove(p) : h.add(p);
    _p.setStringList('hidden', h);
    notifyListeners();
  }

  void markSeen(String p) {
    if (!isFresh(p)) return;
    _p.setStringList('fresh', fresh.where((e) => e != p).toList());
    notifyListeners();
  }

  /// Keeps page order in step with what is installed: removed apps drop
  /// out, new ones go to the end of the last page and get a dot.
  void sync(List<AppInfo> installed) {
    final pkgs = installed.map((a) => a.package).toSet();
    final firstRun = !_p.containsKey('order');
    final order = this.order.where(pkgs.contains).toList();
    final known = order.toSet();
    final added = installed.where((a) => !known.contains(a.package)).toList()
      ..sort((a, b) => a.installed.compareTo(b.installed));
    order.addAll(added.map((a) => a.package));

    final fresh = this.fresh.where(pkgs.contains).toList();
    if (!firstRun) fresh.addAll(added.map((a) => a.package));

    final changed = added.isNotEmpty ||
        order.length != this.order.length ||
        fresh.length != this.fresh.length;
    _p.setStringList('order', order);
    _p.setStringList('fresh', fresh);
    _p.setStringList('dock', dock.where(pkgs.contains).toList());
    _p.setStringList('hidden', hidden.where(pkgs.contains).toList());
    if (changed) notifyListeners();
  }
}
