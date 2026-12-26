import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';
import 'group_sync_service.dart';

/// Storage abstraction allowing seamless replacement with SQLite / Hive /
/// SharedPreferences without changing UI or controller logic.
abstract class OfflineStore {
  Future<List<MeetingPoint>> loadMeetingPoints();
  Future<void> saveMeetingPoints(List<MeetingPoint> points);

  Future<List<SavedShelter>> loadShelters();
  Future<void> saveShelters(List<SavedShelter> shelters);

  Future<bool?> loadElderlyMode();
  Future<void> saveElderlyMode(bool value);

  Future<bool?> loadBatterySaverMode();
  Future<void> saveBatterySaverMode(bool value);

  Future<SyncConfig?> loadSyncConfig();
  Future<void> saveSyncConfig(SyncConfig config);
}

/// Shared initial Makkah and Mina seed data used on first launch and in tests.
List<MeetingPoint> defaultSeededMeetingPoints() => const [
  MeetingPoint(
    id: 'm1',
    title: 'باب الملك فهد (رقم 79)',
    landmark: 'بجانب السارية الرخامية يسار المدخل الرئيسي',
    scheduledTime: 'بعد صلاة العصر بـ 15 دقيقة',
    photoHint: 'بوابة رخامية واضحة — لوحة 79 الخضراء',
    note: 'ننتظر عند الظل القريب من برادات المياه.',
    location: GeoPoint(lat: 21.4212, lng: 39.8251),
    createdBy: 'أحمد',
  ),
  MeetingPoint(
    id: 'm2',
    title: 'مخيم منى — الممر الرابع',
    landmark: 'أمام خيمة الإسعاف وبجوار نقطة المياه 12',
    scheduledTime: 'الساعة 9:30 مساءً',
    photoHint: 'خيمة بيضاء برقم 402/ب',
    note: 'التجمع قبل الانطلاق نحو الجمرات.',
    location: GeoPoint(lat: 21.4133, lng: 39.8933),
    createdBy: 'المشرف سالم',
  ),
];

List<SavedShelter> defaultSeededShelters() => const [
  SavedShelter(
    id: 's1',
    type: ShelterType.tent,
    name: 'خيمة منى (402/ب)',
    campOrDistrict: 'مربع 63 — شارع الملك فهد',
    doorOrRoom: 'الباب الشرقي — سرير رقم 14',
    photoHint: 'علم أخضر + لافتة بيضاء 402',
    location: GeoPoint(lat: 21.4133, lng: 39.8933),
  ),
  SavedShelter(
    id: 's2',
    type: ShelterType.hotel,
    name: 'فندق دار التقوى',
    campOrDistrict: 'المنطقة المركزية — شارع إبراهيم الخليل',
    doorOrRoom: 'الدور 7 — غرفة 712',
    photoHint: 'واجهة حجرية بجانب الصيدلية',
    location: GeoPoint(lat: 21.4189, lng: 39.8238),
  ),
];

/// Persistent offline store backed by [SharedPreferences].
/// Data stays safely on device even when cellular service is unavailable.
class PrefsOfflineStore implements OfflineStore {
  static const String _keyMeetingPoints = 'netlaqa_meeting_points_v1';
  static const String _keyShelters = 'netlaqa_shelters_v1';
  static const String _keyElderlyMode = 'netlaqa_elderly_mode_v1';
  static const String _keyBatterySaver = 'netlaqa_battery_saver_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<List<MeetingPoint>> loadMeetingPoints() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyMeetingPoints);
    if (raw == null || raw.isEmpty) {
      final seeded = List<MeetingPoint>.from(defaultSeededMeetingPoints());
      await saveMeetingPoints(seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      return decoded
          .whereType<Map<String, Object?>>()
          .map(MeetingPoint.fromJson)
          .toList();
    } catch (_) {
      return List<MeetingPoint>.from(defaultSeededMeetingPoints());
    }
  }

  @override
  Future<void> saveMeetingPoints(List<MeetingPoint> points) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(points.map((p) => p.toJson()).toList());
    await prefs.setString(_keyMeetingPoints, encoded);
  }

  @override
  Future<List<SavedShelter>> loadShelters() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyShelters);
    if (raw == null || raw.isEmpty) {
      final seeded = List<SavedShelter>.from(defaultSeededShelters());
      await saveShelters(seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      return decoded
          .whereType<Map<String, Object?>>()
          .map(SavedShelter.fromJson)
          .toList();
    } catch (_) {
      return List<SavedShelter>.from(defaultSeededShelters());
    }
  }

  @override
  Future<void> saveShelters(List<SavedShelter> shelters) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(shelters.map((s) => s.toJson()).toList());
    await prefs.setString(_keyShelters, encoded);
  }

  @override
  Future<bool?> loadElderlyMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyElderlyMode);
  }

  @override
  Future<void> saveElderlyMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyElderlyMode, value);
  }

  @override
  Future<bool?> loadBatterySaverMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyBatterySaver);
  }

  @override
  Future<void> saveBatterySaverMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyBatterySaver, value);
  }

  static const String _keySyncConfig = 'netlaqa_sync_config_v1';

  @override
  Future<SyncConfig?> loadSyncConfig() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keySyncConfig);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return SyncConfig.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSyncConfig(SyncConfig config) async {
    final prefs = await _prefs;
    await prefs.setString(_keySyncConfig, jsonEncode(config.toJson()));
  }
}

/// Zero-dependency in-memory store used for fast deterministic widget tests.
class SeededOfflineStore implements OfflineStore {
  List<MeetingPoint> _meetingPoints = List<MeetingPoint>.from(
    defaultSeededMeetingPoints(),
  );
  List<SavedShelter> _shelters = List<SavedShelter>.from(
    defaultSeededShelters(),
  );
  bool? _elderlyMode;
  bool? _batterySaverMode;
  SyncConfig? _syncConfig;

  @override
  Future<List<MeetingPoint>> loadMeetingPoints() async =>
      List<MeetingPoint>.from(_meetingPoints);

  @override
  Future<void> saveMeetingPoints(List<MeetingPoint> points) async {
    _meetingPoints = List<MeetingPoint>.from(points);
  }

  @override
  Future<List<SavedShelter>> loadShelters() async =>
      List<SavedShelter>.from(_shelters);

  @override
  Future<void> saveShelters(List<SavedShelter> shelters) async {
    _shelters = List<SavedShelter>.from(shelters);
  }

  @override
  Future<bool?> loadElderlyMode() async => _elderlyMode;

  @override
  Future<void> saveElderlyMode(bool value) async {
    _elderlyMode = value;
  }

  @override
  Future<bool?> loadBatterySaverMode() async => _batterySaverMode;

  @override
  Future<void> saveBatterySaverMode(bool value) async {
    _batterySaverMode = value;
  }

  @override
  Future<SyncConfig?> loadSyncConfig() async => _syncConfig;

  @override
  Future<void> saveSyncConfig(SyncConfig config) async {
    _syncConfig = config;
  }
}
