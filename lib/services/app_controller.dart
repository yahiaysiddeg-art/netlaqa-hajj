import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/geo_math.dart';
import '../models/app_models.dart';
import 'device_services.dart';
import 'group_sync_service.dart';
import 'offline_store.dart';

/// Central state controller for Netlaqa fi Al-Hajj.
/// Connects persistent offline storage and real device plugins (GPS, compass,
/// camera, phone/SMS, optional Supabase sync) while falling back gracefully.
class AppController extends ChangeNotifier {
  AppController({
    required this._store,
    DeviceServicesBundle? deviceServices,
    GroupSyncService? syncService,
  }) : _device = deviceServices ?? DeviceServicesBundle.noop(),
       _syncService = syncService ?? const NoopGroupSyncService();

  final OfflineStore _store;
  final DeviceServicesBundle _device;
  final GroupSyncService _syncService;

  static const String groupName = 'عائلة أحمد';
  static const String groupInviteCode = 'HJG-482';

  SyncConfig syncConfig = const SyncConfig();
  bool isSyncing = false;
  String? lastSyncStatus;

  int activeTabIndex = 0;
  bool offlineMode = false;
  bool batterySaverMode = true;
  bool elderlyMode = false;
  double deviceHeadingDeg = 18.0;
  String myQuickStatus = 'في طريقي';
  String selectedTargetId = 'c1';
  HelpCardLanguage selectedHelpLanguage = HelpCardLanguage.ar;

  bool liveGpsActive = false;
  bool hasLiveGpsFix = false;
  bool isFetchingGps = false;
  bool compassSensorActive = false;
  String? lastSensorNotice;

  StreamSubscription<GeoPoint>? _gpsSubscription;
  StreamSubscription<double>? _compassSubscription;

  /// Current pilgrim location (defaults near Masjid al-Haram until first GPS fix).
  GeoPoint myLocation = const GeoPoint(lat: 21.422487, lng: 39.826206);

  final EmergencyProfile emergencyProfile = const EmergencyProfile(
    fullName: 'عبد الله أحمد محمد',
    ageYears: 68,
    bloodType: 'O+',
    campaignName: 'حملة النور',
    tentNumber: 'مخيم 402/ب (مربع 63)',
    hotelName: 'فندق دار التقوى — غرفة 712',
    companionPhone: '+966 50 000 0482',
    medicalNote: 'يفضل عدم التعرض للشمس طويلاً',
  );

  List<MeetingPoint> meetingPoints = [];
  List<SavedShelter> shelters = [];

  List<CompanionMember> companions = [
    const CompanionMember(
      id: 'c1',
      name: 'الوالد (عبد الله)',
      statusLabel: 'في نقطة اللقاء',
      location: GeoPoint(lat: 21.4215, lng: 39.8255),
      batteryPercent: 64,
      lastSeenLabel: 'منذ دقيقة',
      channel: ConnectionChannel.network,
    ),
    const CompanionMember(
      id: 'c2',
      name: 'فاطمة',
      statusLabel: 'في طريقي',
      location: GeoPoint(lat: 21.4234, lng: 39.8271),
      batteryPercent: 82,
      lastSeenLabel: 'الآن',
      channel: ConnectionChannel.bluetoothMesh,
    ),
    const CompanionMember(
      id: 'c3',
      name: 'محمد',
      statusLabel: 'عند الفندق',
      location: GeoPoint(lat: 21.4192, lng: 39.8241),
      batteryPercent: 41,
      lastSeenLabel: 'منذ 4 دقائق',
      channel: ConnectionChannel.cachedOffline,
    ),
  ];

  List<HajjAlert> alerts = [
    const HajjAlert(
      id: 'a1',
      kind: AlertKind.prayer,
      title: 'صلاة العصر بعد 22 دقيقة',
      body: 'استعد للالتقاء عند باب الملك فهد (79) بعد الصلاة بـ 15 دقيقة.',
      timeLabel: '03:20 م',
    ),
    const HajjAlert(
      id: 'a2',
      kind: AlertKind.campaignMovement,
      title: 'تحرك الحافلة إلى عرفات',
      body: 'التجمع أمام الخيمة 402/ب الساعة 6:30 صباحاً. أبلغنا إذا تأخرت.',
      timeLabel: '05:45 م',
    ),
    const HajjAlert(
      id: 'a3',
      kind: AlertKind.checkIn,
      title: 'الوالد (عبد الله): وصلت نقطة اللقاء',
      body: 'أنا جالس بجانب برادات المياه عند لوحة 79.',
      timeLabel: '03:18 م',
    ),
  ];

  bool _initialized = false;
  bool get isInitialized => _initialized;

  int get gpsIntervalSeconds => batterySaverMode ? 60 : 5;

  Future<void> initialize() async {
    if (_initialized) return;
    meetingPoints = await _store.loadMeetingPoints();
    shelters = await _store.loadShelters();
    elderlyMode = (await _store.loadElderlyMode()) ?? elderlyMode;
    batterySaverMode =
        (await _store.loadBatterySaverMode()) ?? batterySaverMode;
    syncConfig = (await _store.loadSyncConfig()) ?? syncConfig;
    _initialized = true;
    _startCompassStream();
    notifyListeners();
  }

  Future<void> updateSyncConfig(SyncConfig next) async {
    syncConfig = next;
    await _store.saveSyncConfig(next);
    notifyListeners();
  }

  Future<String> syncNow() async {
    if (offlineMode) {
      lastSyncStatus = 'وضع الأوفلاين مفعّل — أوقفه للمزامنة السحابية.';
      notifyListeners();
      return lastSyncStatus!;
    }
    if (!syncConfig.isActive) {
      lastSyncStatus = 'المزامنة السحابية غير مفعلة — يمكنك ضبطها من الإعدادات.';
      notifyListeners();
      return lastSyncStatus!;
    }

    isSyncing = true;
    notifyListeners();

    final result = await _syncService.syncAll(
      config: syncConfig,
      myLocation: myLocation,
      myStatus: myQuickStatus,
      localMeetingPoints: meetingPoints,
      localAlerts: alerts,
    );

    isSyncing = false;
    lastSyncStatus = result.messageAr;
    if (result.ok) {
      if (result.members != null && result.members!.isNotEmpty) {
        companions = result.members!;
      }
      if (result.meetingPoints != null && result.meetingPoints!.isNotEmpty) {
        meetingPoints = result.meetingPoints!;
        await _store.saveMeetingPoints(meetingPoints);
      }
      if (result.alerts != null && result.alerts!.isNotEmpty) {
        alerts = result.alerts!;
      }
    }
    notifyListeners();
    return result.messageAr;
  }

  void _startCompassStream() {
    _compassSubscription?.cancel();
    _compassSubscription = _device.compass.headingStream().listen(
      (heading) {
        compassSensorActive = true;
        deviceHeadingDeg = heading;
        notifyListeners();
      },
      onError: (_) {
        compassSensorActive = false;
      },
    );
  }

  Future<String?> refreshMyLocation() async {
    isFetchingGps = true;
    notifyListeners();

    final result = await _device.location.getCurrentLocation(
      batterySaver: batterySaverMode,
    );
    isFetchingGps = false;

    if (result.point != null) {
      myLocation = result.point!;
      hasLiveGpsFix = true;
      lastSensorNotice = 'تم تحديث موقعك الفعلي عبر GPS';
      notifyListeners();
      return null;
    }

    lastSensorNotice = result.errorMessageAr;
    notifyListeners();
    return result.errorMessageAr;
  }

  Future<void> toggleLiveGps() async {
    if (liveGpsActive) {
      await _gpsSubscription?.cancel();
      _gpsSubscription = null;
      liveGpsActive = false;
      lastSensorNotice = 'تم إيقاف التتبع المباشر لتوفير البطارية';
      notifyListeners();
      return;
    }

    liveGpsActive = true;
    await refreshMyLocation();
    _restartGpsStream();
    notifyListeners();
  }

  void _restartGpsStream() {
    _gpsSubscription?.cancel();
    _gpsSubscription = _device.location
        .positionStream(batterySaver: batterySaverMode)
        .listen(
          (point) {
            myLocation = point;
            hasLiveGpsFix = true;
            notifyListeners();
          },
          onError: (_) {
            liveGpsActive = false;
            notifyListeners();
          },
        );
  }

  Future<String?> pickPhoto({required bool fromCamera}) {
    return _device.media.pickImagePath(fromCamera: fromCamera);
  }

  Future<bool> callCompanion() {
    return _device.comm.callPhone(emergencyProfile.companionPhone);
  }

  Future<bool> sendMeetingSms(MeetingPoint point) {
    return _device.comm.composeSms(body: GeoMath.encodeMeetingSms(point));
  }

  Future<bool> sendSosSms(String smsPayload) {
    return _device.comm.composeSms(
      body: smsPayload,
      phoneNumber: emergencyProfile.companionPhone,
    );
  }

  void setTab(int index) {
    activeTabIndex = index;
    notifyListeners();
  }

  void toggleOfflineMode() {
    offlineMode = !offlineMode;
    notifyListeners();
  }

  Future<void> toggleBatterySaver() async {
    batterySaverMode = !batterySaverMode;
    await _store.saveBatterySaverMode(batterySaverMode);
    if (liveGpsActive) {
      _restartGpsStream();
    }
    notifyListeners();
  }

  Future<void> toggleElderlyMode() async {
    elderlyMode = !elderlyMode;
    await _store.saveElderlyMode(elderlyMode);
    notifyListeners();
  }

  void updateHeading(double degrees) {
    compassSensorActive = false;
    deviceHeadingDeg = (degrees % 360.0 + 360.0) % 360.0;
    notifyListeners();
  }

  void selectHelpLanguage(HelpCardLanguage language) {
    selectedHelpLanguage = language;
    notifyListeners();
  }

  void guideToTarget(String targetId) {
    selectedTargetId = targetId;
    activeTabIndex = 1;
    notifyListeners();
  }

  void selectTarget(String targetId) {
    selectedTargetId = targetId;
    notifyListeners();
  }

  List<RadarTarget> get availableTargets {
    final list = <RadarTarget>[];
    for (final c in companions) {
      list.add(
        RadarTarget(
          id: c.id,
          label: c.name,
          subtitle: '${c.statusLabel} • ${c.channel.labelAr}',
          location: c.location,
          categoryLabel: 'مرافق',
        ),
      );
    }
    for (final s in shelters) {
      list.add(
        RadarTarget(
          id: s.id,
          label: s.name,
          subtitle: '${s.campOrDistrict} (محفوظ أوفلاين)',
          location: s.location,
          categoryLabel: s.type == ShelterType.tent ? 'خيمة' : 'فندق',
        ),
      );
    }
    for (final m in meetingPoints) {
      list.add(
        RadarTarget(
          id: m.id,
          label: m.title,
          subtitle: m.scheduledTime,
          location: m.location,
          categoryLabel: 'نقطة لقاء',
        ),
      );
    }
    return list;
  }

  RadarTarget get currentTarget {
    final targets = availableTargets;
    return targets.firstWhere(
      (t) => t.id == selectedTargetId,
      orElse: () => targets.first,
    );
  }

  Future<void> addMeetingPoint({
    required String title,
    required String landmark,
    required String scheduledTime,
    String note = '',
    String photoHint = 'وصف مرئي محفوظ',
    String? localPhotoPath,
  }) async {
    final point = MeetingPoint(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      landmark: landmark.trim(),
      scheduledTime: scheduledTime.trim(),
      photoHint: localPhotoPath != null ? 'صورة مرفقة محفوظة محلياً' : photoHint,
      note: note.trim().isEmpty
          ? (offlineMode
                ? 'محفوظ محلياً وسيُرسل تلقائياً عند توفر الشبكة'
                : 'تمت مشاركتها مع المجموعة')
          : note.trim(),
      location: hasLiveGpsFix
          ? myLocation
          : GeoPoint(
              lat: myLocation.lat + 0.0011,
              lng: myLocation.lng - 0.0009,
            ),
      createdBy: 'أنت',
      localPhotoPath: localPhotoPath,
      pendingSync: offlineMode,
    );

    meetingPoints = [point, ...meetingPoints];
    await _store.saveMeetingPoints(meetingPoints);
    if (syncConfig.isActive && !offlineMode) {
      unawaited(
        _syncService.pushMeetingPoint(config: syncConfig, point: point),
      );
    }
    notifyListeners();
  }

  Future<void> saveCurrentLocationAsShelter({
    required String name,
    required ShelterType type,
    required String campOrDistrict,
    required String doorOrRoom,
    String? localPhotoPath,
  }) async {
    final shelter = SavedShelter(
      id: 's_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      name: name.trim(),
      campOrDistrict: campOrDistrict.trim(),
      doorOrRoom: doorOrRoom.trim(),
      photoHint: localPhotoPath != null
          ? 'صورة مرفقة محفوظة أوفلاين'
          : 'تم حفظ الإحداثيات أوفلاين',
      location: myLocation,
      localPhotoPath: localPhotoPath,
    );

    shelters = [shelter, ...shelters];
    await _store.saveShelters(shelters);
    notifyListeners();
  }

  void sendQuickStatus(String status) {
    myQuickStatus = status;
    final alert = HajjAlert(
      id: 'a_${DateTime.now().millisecondsSinceEpoch}',
      kind: AlertKind.checkIn,
      title: '${syncConfig.displayName}: $status',
      body: offlineMode
          ? 'محفوظ في قائمة انتظار SMS / البلوتوث القريب.'
          : 'تم إرسال الحالة إلى جميع أعضاء المجموعة.',
      timeLabel: 'الآن',
      queuedOffline: offlineMode,
    );
    alerts = [alert, ...alerts];
    if (syncConfig.isActive && !offlineMode) {
      unawaited(_syncService.pushAlert(config: syncConfig, alert: alert));
    }
    notifyListeners();
  }

  /// Generates a compact SMS beacon and pushes a high-priority SOS alert.
  String triggerSosAlert() {
    final smsPayload = GeoMath.encodeSosSms(
      profile: emergencyProfile,
      lastLocation: myLocation,
    );
    final alert = HajjAlert(
      id: 'sos_${DateTime.now().millisecondsSinceEpoch}',
      kind: AlertKind.emergency,
      title: 'نداء طوارئ SOS نشط',
      body: 'تم تجهيز بث الإحداثيات عبر SMS: $smsPayload',
      timeLabel: 'الآن',
      queuedOffline: offlineMode,
    );
    alerts = [alert, ...alerts];
    if (syncConfig.isActive && !offlineMode) {
      unawaited(_syncService.pushAlert(config: syncConfig, alert: alert));
    }
    activeTabIndex = 4;
    notifyListeners();
    return smsPayload;
  }

  @override
  void dispose() {
    _gpsSubscription?.cancel();
    _compassSubscription?.cancel();
    super.dispose();
  }
}
