import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'site.dart';

class SiteStore {
  static const _sitesKey = 'sites';
  static String _cookieKey(String id) => 'cookies_$id';

  static Future<List<Site>> loadSites() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_sitesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Site.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> saveSites(List<Site> sites) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _sitesKey, jsonEncode(sites.map((s) => s.toJson()).toList()));
  }

  static Future<List<Map<String, dynamic>>> loadCookies(String id) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_cookieKey(id));
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  static Future<void> saveCookies(
      String id, List<Map<String, dynamic>> cookies) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_cookieKey(id), jsonEncode(cookies));
  }

  static Future<void> deleteCookies(String id) async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_cookieKey(id));
  }
}
