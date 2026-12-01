import 'app_info.dart';

/// Automatic app categories (Smart Launcher-style), from Android's own
/// app category plus a few name hints for apps that don't declare one.
const categoryOrder = ['social', 'work', 'maps', 'media', 'music', 'games', 'news', 'tools', 'other'];

// android.content.pm.ApplicationInfo.CATEGORY_*
const _android = {
  0: 'games', 1: 'music', 2: 'media', 3: 'media', 4: 'social',
  5: 'news', 6: 'maps', 7: 'work', 8: 'tools',
};

const _hints = <String, List<String>>{
  'social': ['whatsapp', 'telegram', 'instagram', 'facebook', 'messenger', 'snapchat', 'twitter', 'tiktok', 'viber', 'signal', 'discord', 'threads', 'mms', 'messaging', 'contacts', 'dialer', 'phone'],
  'work': ['docs', 'sheets', 'slides', 'office', 'word', 'excel', 'powerpoint', 'drive', 'gmail', 'outlook', 'mail', 'calendar', 'notes', 'keep', 'notion', 'teams', 'zoom', 'meet', 'slack', 'claude', 'chatgpt', 'gemini', 'sgis', 'gims', 'pdf'],
  'maps': ['map', 'qfield', 'earth', 'waze', 'gps', 'careem', 'uber', 'navigation'],
  'media': ['camera', 'gallery', 'photo', 'youtube', 'video', 'netflix', 'shahid', 'vidsave', 'player', 'lens', 'capcut'],
  'music': ['music', 'spotify', 'anghami', 'soundcloud', 'audio', 'podcast', 'radio'],
  'games': ['game', 'pubg', 'clash', 'minecraft', 'roblox'],
  'news': ['news', 'reddit', 'feed'],
  'tools': ['settings', 'clock', 'calculator', 'files', 'filemanager', 'vending', 'store', 'security', 'cleaner', 'weather', 'recorder', 'compass', 'scanner', 'flashlight', 'goodlock', 'theme', 'wallet', 'authenticator', 'vpn', 'browser', 'chrome', 'firefox'],
};

String categoryOf(AppInfo a) {
  final pkg = a.package.toLowerCase();
  final label = a.label.toLowerCase();
  for (final e in _hints.entries) {
    for (final h in e.value) {
      if (pkg.contains(h) || label.contains(h)) return e.key;
    }
  }
  return _android[a.category] ?? 'other';
}
