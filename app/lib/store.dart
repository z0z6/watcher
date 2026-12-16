import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'geo.dart';
import 'models.dart';

class Store {
  static Future<Settings> loadSettings() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('settings');
    if (raw == null) return Settings();
    try {
      return Settings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Settings();   // uszkodzone ustawienia: start z domyślnymi zamiast awarii przy uruchomieniu
    }
  }

  static Future<void> saveSettings(Settings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('settings', jsonEncode(s.toJson()));
  }

  static Future<void> saveLastPos(LatLon pos) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('lastPos', jsonEncode([pos.lat, pos.lon]));
  }

  static Future<LatLon?> loadLastPos() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('lastPos');
    if (raw == null) return null;
    try {
      final l = jsonDecode(raw) as List;
      return LatLon((l[0] as num).toDouble(), (l[1] as num).toDouble());
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveFeedCache(String json) async =>
      (await SharedPreferences.getInstance()).setString('feedCache', json);

  static Future<String?> loadFeedCache() async =>
      (await SharedPreferences.getInstance()).getString('feedCache');

  /// ETag ostatnio pobranego feedu - powiązany z adresem, żeby zmiana źródła nie dawała fałszywego 304.
  static Future<String?> loadFeedEtag(String url) async {
    final p = await SharedPreferences.getInstance();
    return p.getString('feedEtagUrl') == url ? p.getString('feedEtag') : null;
  }

  static Future<void> saveFeedEtag(String url, String? etag) async {
    final p = await SharedPreferences.getInstance();
    if (etag == null || etag.isEmpty) {
      await p.remove('feedEtag');
      return;
    }
    await p.setString('feedEtagUrl', url);
    await p.setString('feedEtag', etag);
  }

  /// Zdarzenia już widziane w aplikacji (do wykrywania NOWYCH na mapie).
  static Future<Set<String>> loadSeen() async =>
      ((await SharedPreferences.getInstance()).getStringList('seen') ?? []).toSet();

  static Future<void> saveSeen(Set<String> s) async {
    final list = s.toList();
    final tail = list.length > 500 ? list.sublist(list.length - 500) : list;
    await (await SharedPreferences.getInstance()).setStringList('seen', tail);
  }

  static Future<Set<String>> loadNotified() async =>
      ((await SharedPreferences.getInstance()).getStringList('notified') ?? []).toSet();

  static Future<void> saveNotified(Set<String> s) async {
    final list = s.toList();
    final tail = list.length > 300 ? list.sublist(list.length - 300) : list;
    await (await SharedPreferences.getInstance()).setStringList('notified', tail);
  }
}
