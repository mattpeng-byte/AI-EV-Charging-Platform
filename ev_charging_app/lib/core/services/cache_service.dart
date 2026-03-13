import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/models/charging_station.dart';
import '../utils/logger.dart';

/// Offline cache for stations, user preferences, and map tiles metadata.
class CacheService {
  static const _keyStations = 'cached_stations';
  static const _keyStationsTimestamp = 'cached_stations_ts';
  static const _keyUserPrefs = 'user_prefs';
  static const Duration _stationTtl = Duration(minutes: 5);
  static const Duration _mapTileTtl = Duration(hours: 1);

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    AppLogger.info('CacheService initialized');
  }

  // ─── Stations ──────────────────────────────────────────────────────────────

  Future<void> saveStations(List<ChargingStation> stations) async {
    final json = jsonEncode(stations.map((s) => s.toJson()).toList());
    await _prefs.setString(_keyStations, json);
    await _prefs.setInt(
        _keyStationsTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  List<ChargingStation>? getStations() {
    final ts = _prefs.getInt(_keyStationsTimestamp);
    if (ts == null) return null;
    final age = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(ts));
    if (age > _stationTtl) {
      AppLogger.info('Station cache expired (${age.inMinutes} min old)');
      return null;
    }
    final raw = _prefs.getString(_keyStations);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((j) => ChargingStation.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  bool get hasValidStationCache {
    final ts = _prefs.getInt(_keyStationsTimestamp);
    if (ts == null) return false;
    final age = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(ts));
    return age <= _stationTtl;
  }

  // ─── User preferences ─────────────────────────────────────────────────────

  Future<void> saveUserPref(String key, dynamic value) async {
    final prefs = _getUserPrefs();
    prefs[key] = value;
    await _prefs.setString(_keyUserPrefs, jsonEncode(prefs));
  }

  T? getUserPref<T>(String key) {
    return _getUserPrefs()[key] as T?;
  }

  Map<String, dynamic> _getUserPrefs() {
    final raw = _prefs.getString(_keyUserPrefs);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // ─── Clear ────────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}

final cacheService = CacheService();
