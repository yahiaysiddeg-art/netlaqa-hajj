import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_models.dart';

/// Persisted configuration for optional live group sync (Supabase REST).
/// Falls back cleanly to build-time `--dart-define` values if provided.
class SyncConfig {
  const SyncConfig({
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.groupCode = 'HJG-482',
    this.groupName = 'عائلة أحمد',
    this.memberId = 'self',
    this.displayName = 'أنت',
    this.enabled = false,
  });

  static const String envSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String envSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String groupCode;
  final String groupName;
  final String memberId;
  final String displayName;
  final bool enabled;

  String get effectiveUrl =>
      supabaseUrl.trim().isNotEmpty ? supabaseUrl.trim() : envSupabaseUrl;

  String get effectiveAnonKey => supabaseAnonKey.trim().isNotEmpty
      ? supabaseAnonKey.trim()
      : envSupabaseAnonKey;

  bool get isConfigured =>
      effectiveUrl.startsWith('https://') && effectiveAnonKey.isNotEmpty;

  bool get isActive => enabled && isConfigured;

  SyncConfig copyWith({
    String? supabaseUrl,
    String? supabaseAnonKey,
    String? groupCode,
    String? groupName,
    String? memberId,
    String? displayName,
    bool? enabled,
  }) {
    return SyncConfig(
      supabaseUrl: supabaseUrl ?? this.supabaseUrl,
      supabaseAnonKey: supabaseAnonKey ?? this.supabaseAnonKey,
      groupCode: groupCode ?? this.groupCode,
      groupName: groupName ?? this.groupName,
      memberId: memberId ?? this.memberId,
      displayName: displayName ?? this.displayName,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, Object?> toJson() => {
    'supabaseUrl': supabaseUrl,
    'supabaseAnonKey': supabaseAnonKey,
    'groupCode': groupCode,
    'groupName': groupName,
    'memberId': memberId,
    'displayName': displayName,
    'enabled': enabled,
  };

  factory SyncConfig.fromJson(Map<String, Object?> json) => SyncConfig(
    supabaseUrl: (json['supabaseUrl'] as String?) ?? '',
    supabaseAnonKey: (json['supabaseAnonKey'] as String?) ?? '',
    groupCode: (json['groupCode'] as String?) ?? 'HJG-482',
    groupName: (json['groupName'] as String?) ?? 'عائلة أحمد',
    memberId: (json['memberId'] as String?) ?? 'self',
    displayName: (json['displayName'] as String?) ?? 'أنت',
    enabled: (json['enabled'] as bool?) ?? false,
  );
}

class SyncResult {
  const SyncResult({
    required this.ok,
    required this.messageAr,
    this.members,
    this.meetingPoints,
    this.alerts,
  });

  final bool ok;
  final String messageAr;
  final List<CompanionMember>? members;
  final List<MeetingPoint>? meetingPoints;
  final List<HajjAlert>? alerts;
}

abstract class GroupSyncService {
  Future<SyncResult> syncAll({
    required SyncConfig config,
    required GeoPoint myLocation,
    required String myStatus,
    required List<MeetingPoint> localMeetingPoints,
    required List<HajjAlert> localAlerts,
  });

  Future<bool> pushMeetingPoint({
    required SyncConfig config,
    required MeetingPoint point,
  });

  Future<bool> pushAlert({
    required SyncConfig config,
    required HajjAlert alert,
  });
}

/// Real Supabase REST API sync client requiring zero native Firebase config.
class SupabaseGroupSyncService implements GroupSyncService {
  SupabaseGroupSyncService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> _headers(SyncConfig config, {String? prefer}) => {
    'apikey': config.effectiveAnonKey,
    'Authorization': 'Bearer ${config.effectiveAnonKey}',
    'Content-Type': 'application/json',
    'Prefer': ?prefer,
  };

  Uri _endpoint(
    SyncConfig config,
    String path, [
    Map<String, String>? query,
  ]) {
    final base = config.effectiveUrl.replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$base/rest/v1/$path').replace(queryParameters: query);
  }

  Future<void> _ensureGroup(SyncConfig config) async {
    await _client.post(
      _endpoint(config, 'hajj_groups', {'on_conflict': 'code'}),
      headers: _headers(config, prefer: 'resolution=ignore-duplicates'),
      body: jsonEncode({
        'code': config.groupCode.trim().toUpperCase(),
        'name': config.groupName.trim().isEmpty
            ? 'مجموعة حج'
            : config.groupName.trim(),
      }),
    );
  }

  @override
  Future<SyncResult> syncAll({
    required SyncConfig config,
    required GeoPoint myLocation,
    required String myStatus,
    required List<MeetingPoint> localMeetingPoints,
    required List<HajjAlert> localAlerts,
  }) async {
    if (!config.isConfigured) {
      return const SyncResult(
        ok: false,
        messageAr: 'أدخل رابط ومفتاح Supabase لتفعيل المزامنة اللحظية.',
      );
    }

    final code = config.groupCode.trim().toUpperCase();
    try {
      await _ensureGroup(config);

      // Push current pilgrim state
      await _client.post(
        _endpoint(config, 'group_members', {
          'on_conflict': 'group_code,member_id',
        }),
        headers: _headers(config, prefer: 'resolution=merge-duplicates'),
        body: jsonEncode({
          'group_code': code,
          'member_id': config.memberId,
          'name': config.displayName,
          'status_label': myStatus,
          'lat': myLocation.lat,
          'lng': myLocation.lng,
          'battery_percent': 100,
          'channel': 'network',
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );

      // Push locally queued meeting points
      for (final point in localMeetingPoints.where((p) => p.pendingSync)) {
        await pushMeetingPoint(config: config, point: point);
      }

      // Fetch live group members
      final membersResp = await _client.get(
        _endpoint(config, 'group_members', {
          'group_code': 'eq.$code',
          'select': '*',
          'order': 'updated_at.desc',
        }),
        headers: _headers(config),
      );

      final pointsResp = await _client.get(
        _endpoint(config, 'meeting_points', {
          'group_code': 'eq.$code',
          'select': '*',
          'order': 'created_at.desc',
          'limit': '25',
        }),
        headers: _headers(config),
      );

      final alertsResp = await _client.get(
        _endpoint(config, 'hajj_alerts', {
          'group_code': 'eq.$code',
          'select': '*',
          'order': 'created_at.desc',
          'limit': '30',
        }),
        headers: _headers(config),
      );

      if (membersResp.statusCode >= 300 ||
          pointsResp.statusCode >= 300 ||
          alertsResp.statusCode >= 300) {
        return SyncResult(
          ok: false,
          messageAr:
              'تعذر إكمال المزامنة (HTTP ${membersResp.statusCode}/${pointsResp.statusCode}).',
        );
      }

      final membersJson = jsonDecode(membersResp.body) as List<Object?>;
      final members = membersJson
          .whereType<Map<String, Object?>>()
          .where((m) => m['member_id'] != config.memberId)
          .map(
            (m) => CompanionMember(
              id: (m['member_id'] as String?) ?? 'member',
              name: (m['name'] as String?) ?? 'مرافق',
              statusLabel: (m['status_label'] as String?) ?? 'متصل',
              location: GeoPoint(
                lat: ((m['lat'] as num?) ?? 21.4225).toDouble(),
                lng: ((m['lng'] as num?) ?? 39.8262).toDouble(),
              ),
              batteryPercent: ((m['battery_percent'] as num?) ?? 100).round(),
              lastSeenLabel: 'محدّث الآن',
              channel: ConnectionChannel.network,
            ),
          )
          .toList();

      final pointsJson = jsonDecode(pointsResp.body) as List<Object?>;
      final points = pointsJson
          .whereType<Map<String, Object?>>()
          .map(
            (p) => MeetingPoint(
              id: (p['id'] as String?) ?? '',
              title: (p['title'] as String?) ?? '',
              landmark: (p['landmark'] as String?) ?? '',
              scheduledTime: (p['scheduled_time'] as String?) ?? '',
              photoHint: (p['photo_hint'] as String?) ?? '',
              note: (p['note'] as String?) ?? '',
              location: GeoPoint(
                lat: ((p['lat'] as num?) ?? 21.4225).toDouble(),
                lng: ((p['lng'] as num?) ?? 39.8262).toDouble(),
              ),
              createdBy: (p['created_by'] as String?) ?? 'مرافق',
            ),
          )
          .toList();

      final alertsJson = jsonDecode(alertsResp.body) as List<Object?>;
      final alerts = alertsJson
          .whereType<Map<String, Object?>>()
          .map(
            (a) => HajjAlert(
              id: (a['id'] as String?) ?? '',
              kind: _parseAlertKind((a['kind'] as String?) ?? 'checkIn'),
              title: (a['title'] as String?) ?? '',
              body: (a['body'] as String?) ?? '',
              timeLabel: (a['time_label'] as String?) ?? 'الآن',
            ),
          )
          .toList();

      return SyncResult(
        ok: true,
        messageAr:
            'تمت المزامنة مع المجموعة ($code) — ${members.length} مرافق.',
        members: members,
        meetingPoints: points,
        alerts: alerts,
      );
    } catch (_) {
      return const SyncResult(
        ok: false,
        messageAr: 'لا يوجد اتصال بالخادم حالياً — تم الاحتفاظ بالبيانات أوفلاين.',
      );
    }
  }

  @override
  Future<bool> pushMeetingPoint({
    required SyncConfig config,
    required MeetingPoint point,
  }) async {
    if (!config.isActive) return false;
    try {
      await _ensureGroup(config);
      final resp = await _client.post(
        _endpoint(config, 'meeting_points', {'on_conflict': 'id'}),
        headers: _headers(config, prefer: 'resolution=merge-duplicates'),
        body: jsonEncode({
          'id': point.id,
          'group_code': config.groupCode.trim().toUpperCase(),
          'title': point.title,
          'landmark': point.landmark,
          'scheduled_time': point.scheduledTime,
          'photo_hint': point.photoHint,
          'note': point.note,
          'lat': point.location.lat,
          'lng': point.location.lng,
          'created_by': config.displayName,
        }),
      );
      return resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> pushAlert({
    required SyncConfig config,
    required HajjAlert alert,
  }) async {
    if (!config.isActive) return false;
    try {
      await _ensureGroup(config);
      final resp = await _client.post(
        _endpoint(config, 'hajj_alerts', {'on_conflict': 'id'}),
        headers: _headers(config, prefer: 'resolution=merge-duplicates'),
        body: jsonEncode({
          'id': alert.id,
          'group_code': config.groupCode.trim().toUpperCase(),
          'kind': alert.kind.name,
          'title': alert.title,
          'body': alert.body,
          'time_label': alert.timeLabel,
        }),
      );
      return resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  AlertKind _parseAlertKind(String raw) {
    return AlertKind.values.firstWhere(
      (k) => k.name == raw,
      orElse: () => AlertKind.checkIn,
    );
  }
}

class NoopGroupSyncService implements GroupSyncService {
  const NoopGroupSyncService();

  @override
  Future<SyncResult> syncAll({
    required SyncConfig config,
    required GeoPoint myLocation,
    required String myStatus,
    required List<MeetingPoint> localMeetingPoints,
    required List<HajjAlert> localAlerts,
  }) async => const SyncResult(
    ok: false,
    messageAr: 'الوضع المحلي نشط (بدون خادم مزامنة).',
  );

  @override
  Future<bool> pushMeetingPoint({
    required SyncConfig config,
    required MeetingPoint point,
  }) async => false;

  @override
  Future<bool> pushAlert({
    required SyncConfig config,
    required HajjAlert alert,
  }) async => false;
}
