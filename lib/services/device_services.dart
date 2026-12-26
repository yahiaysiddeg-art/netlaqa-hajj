import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/app_models.dart';

/// Result returned when fetching current device GPS coordinates.
class LocationFetchResult {
  const LocationFetchResult({
    this.point,
    this.errorMessageAr,
  });

  final GeoPoint? point;
  final String? errorMessageAr;
}

/// Real device hardware integrations bundled behind simple interfaces so the
/// app works on Android/iOS and remains cleanly testable.
abstract class DeviceLocationService {
  Future<LocationFetchResult> getCurrentLocation({
    required bool batterySaver,
  });

  Stream<GeoPoint> positionStream({required bool batterySaver});
}

abstract class DeviceCompassService {
  Stream<double> headingStream();
}

abstract class DeviceMediaService {
  Future<String?> pickImagePath({required bool fromCamera});
}

abstract class DeviceCommService {
  Future<bool> callPhone(String phoneNumber);
  Future<bool> composeSms({required String body, String? phoneNumber});
}

class DeviceServicesBundle {
  const DeviceServicesBundle({
    required this.location,
    required this.compass,
    required this.media,
    required this.comm,
  });

  final DeviceLocationService location;
  final DeviceCompassService compass;
  final DeviceMediaService media;
  final DeviceCommService comm;

  factory DeviceServicesBundle.platform() => DeviceServicesBundle(
    location: _GeolocatorService(),
    compass: _FlutterCompassService(),
    media: _ImagePickerService(),
    comm: _UrlLauncherCommService(),
  );

  factory DeviceServicesBundle.noop() => const DeviceServicesBundle(
    location: _NoopLocationService(),
    compass: _NoopCompassService(),
    media: _NoopMediaService(),
    comm: _NoopCommService(),
  );
}

class _GeolocatorService implements DeviceLocationService {
  Future<String?> _ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      return 'يرجى تفعيل خدمة الموقع (GPS) على الهاتف أولاً.';
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return 'تم رفض صلاحية الموقع — فعّلها لتحديد مكانك الفعلي.';
    }
    if (permission == LocationPermission.deniedForever) {
      return 'صلاحية الموقع موقوفة نهائياً من إعدادات الهاتف.';
    }
    return null;
  }

  LocationSettings _settings(bool batterySaver) => LocationSettings(
    accuracy: batterySaver ? LocationAccuracy.low : LocationAccuracy.high,
    distanceFilter: batterySaver ? 30 : 5,
  );

  @override
  Future<LocationFetchResult> getCurrentLocation({
    required bool batterySaver,
  }) async {
    try {
      final error = await _ensurePermission();
      if (error != null) return LocationFetchResult(errorMessageAr: error);

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: _settings(batterySaver),
      );
      return LocationFetchResult(
        point: GeoPoint(lat: pos.latitude, lng: pos.longitude),
      );
    } catch (_) {
      return const LocationFetchResult(
        errorMessageAr: 'تعذر قراءة الموقع حالياً — تأكد من توفر إشارة GPS.',
      );
    }
  }

  @override
  Stream<GeoPoint> positionStream({required bool batterySaver}) async* {
    final error = await _ensurePermission();
    if (error != null) return;
    yield* Geolocator.getPositionStream(
      locationSettings: _settings(batterySaver),
    ).map((p) => GeoPoint(lat: p.latitude, lng: p.longitude));
  }
}

class _FlutterCompassService implements DeviceCompassService {
  @override
  Stream<double> headingStream() {
    final events = FlutterCompass.events;
    if (events == null) return const Stream.empty();
    return events
        .map((e) => e.heading)
        .where((h) => h != null && h.isFinite)
        .map((h) => (h! % 360.0 + 360.0) % 360.0);
  }
}

class _ImagePickerService implements DeviceMediaService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> pickImagePath({required bool fromCamera}) async {
    try {
      final file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1280,
      );
      return file?.path;
    } catch (_) {
      return null;
    }
  }
}

class _UrlLauncherCommService implements DeviceCommService {
  @override
  Future<bool> callPhone(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri);
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> composeSms({required String body, String? phoneNumber}) async {
    final cleaned = phoneNumber == null
        ? ''
        : phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(
      scheme: 'sms',
      path: cleaned,
      queryParameters: {'body': body},
    );
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri);
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

class _NoopLocationService implements DeviceLocationService {
  const _NoopLocationService();

  @override
  Future<LocationFetchResult> getCurrentLocation({
    required bool batterySaver,
  }) async => const LocationFetchResult(
    errorMessageAr: 'وضع المعاينة: يتم استخدام الموقع التجريبي.',
  );

  @override
  Stream<GeoPoint> positionStream({required bool batterySaver}) =>
      const Stream.empty();
}

class _NoopCompassService implements DeviceCompassService {
  const _NoopCompassService();

  @override
  Stream<double> headingStream() => const Stream.empty();
}

class _NoopMediaService implements DeviceMediaService {
  const _NoopMediaService();

  @override
  Future<String?> pickImagePath({required bool fromCamera}) async => null;
}

class _NoopCommService implements DeviceCommService {
  const _NoopCommService();

  @override
  Future<bool> callPhone(String phoneNumber) async => false;

  @override
  Future<bool> composeSms({required String body, String? phoneNumber}) async =>
      false;
}
