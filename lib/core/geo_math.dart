import 'dart:math' as math;

import '../models/app_models.dart';

/// Pure mathematical and compact-protocol helpers designed for weak or
/// disconnected Hajj networks (SMS fallback and BLE payloads).
class GeoMath {
  GeoMath._();

  static const double _earthRadiusMeters = 6371000.0;

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
  static double _toDegrees(double radians) => radians * 180.0 / math.pi;

  /// Calculates great-circle distance between two coordinates in meters.
  static int distanceMeters(GeoPoint from, GeoPoint to) {
    final dLat = _toRadians(to.lat - from.lat);
    final dLng = _toRadians(to.lng - from.lng);
    final lat1 = _toRadians(from.lat);
    final lat2 = _toRadians(to.lat);

    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return (_earthRadiusMeters * c).round();
  }

  /// Calculates initial forward bearing from [from] to [to] in degrees [0, 360).
  static double bearingDegrees(GeoPoint from, GeoPoint to) {
    final lat1 = _toRadians(from.lat);
    final lat2 = _toRadians(to.lat);
    final dLng = _toRadians(to.lng - from.lng);

    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    final raw = _toDegrees(math.atan2(y, x));
    return (raw + 360.0) % 360.0;
  }

  /// Calculates relative rotation angle for the radar arrow given the user's
  /// current compass heading in degrees [0, 360).
  static double relativeArrowDegrees({
    required double targetBearingDeg,
    required double deviceHeadingDeg,
  }) {
    return (targetBearingDeg - deviceHeadingDeg + 360.0) % 360.0;
  }

  /// Returns a concise Arabic cardinal direction label.
  static String cardinalArabic(double bearingDeg) {
    const labels = <String>[
      'شمال',
      'شمال شرق',
      'شرق',
      'جنوب شرق',
      'جنوب',
      'جنوب غرب',
      'غرب',
      'شمال غرب',
    ];
    final normalized = (bearingDeg % 360.0 + 360.0) % 360.0;
    final index = (normalized / 45.0).round() % labels.length;
    return labels[index];
  }

  /// Formats distance in Arabic meters/kilometers.
  static String formatDistanceArabic(int meters) {
    if (meters >= 1000) {
      return '${(meters / 1000.0).toStringAsFixed(2)} كم';
    }
    return '$meters متر';
  }

  /// Encodes a meeting point into an ultra-compact SMS-friendly payload.
  static String encodeMeetingSms(MeetingPoint point) {
    return 'NTQ|${point.title}|${point.location.lat.toStringAsFixed(4)},'
        '${point.location.lng.toStringAsFixed(4)}|${point.scheduledTime}';
  }

  /// Encodes an emergency SOS beacon into a compact SMS payload.
  static String encodeSosSms({
    required EmergencyProfile profile,
    required GeoPoint lastLocation,
  }) {
    return 'SOS|${profile.fullName}|'
        '${lastLocation.lat.toStringAsFixed(5)},'
        '${lastLocation.lng.toStringAsFixed(5)}|'
        '${profile.campaignName}';
  }

  /// Decodes a compact `NTQ|title|lat,lng|time` SMS string if valid.
  static Map<String, Object>? tryDecodeMeetingSms(String raw) {
    final parts = raw.trim().split('|');
    if (parts.length < 4 || parts[0] != 'NTQ') return null;
    final coords = parts[2].split(',');
    if (coords.length != 2) return null;
    final lat = double.tryParse(coords[0]);
    final lng = double.tryParse(coords[1]);
    if (lat == null || lng == null) return null;
    return {
      'title': parts[1],
      'lat': lat,
      'lng': lng,
      'scheduledTime': parts[3],
    };
  }
}
