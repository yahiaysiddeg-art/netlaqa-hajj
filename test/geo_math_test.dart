import 'package:flutter_test/flutter_test.dart';
import 'package:netlaqa_hajj/core/geo_math.dart';
import 'package:netlaqa_hajj/models/app_models.dart';

void main() {
  group('GeoMath', () {
    const haram = GeoPoint(lat: 21.4225, lng: 39.8262);
    const mina = GeoPoint(lat: 21.4133, lng: 39.8933);

    test('computes realistic distance between Masjid al-Haram and Mina', () {
      final meters = GeoMath.distanceMeters(haram, mina);
      expect(meters, greaterThan(6500));
      expect(meters, lessThan(7500));
    });

    test('computes east-southeast bearing toward Mina', () {
      final bearing = GeoMath.bearingDegrees(haram, mina);
      expect(bearing, greaterThan(90));
      expect(bearing, lessThan(110));
      expect(GeoMath.cardinalArabic(bearing), 'شرق');
    });

    test('normalizes relative arrow angle into [0, 360)', () {
      expect(
        GeoMath.relativeArrowDegrees(
          targetBearingDeg: 30,
          deviceHeadingDeg: 60,
        ),
        330,
      );
      expect(
        GeoMath.relativeArrowDegrees(
          targetBearingDeg: 180,
          deviceHeadingDeg: 45,
        ),
        135,
      );
    });

    test('encodes and decodes compact meeting point SMS payload', () {
      const point = MeetingPoint(
        id: 'm1',
        title: 'باب الملك فهد',
        landmark: 'يسار المدخل',
        scheduledTime: 'بعد العصر',
        photoHint: 'لوحة 79',
        note: 'عند الظل',
        location: GeoPoint(lat: 21.4212, lng: 39.8251),
        createdBy: 'أحمد',
      );
      final sms = GeoMath.encodeMeetingSms(point);
      expect(sms, startsWith('NTQ|'));

      final decoded = GeoMath.tryDecodeMeetingSms(sms);
      expect(decoded, isNotNull);
      expect(decoded!['title'], 'باب الملك فهد');
      expect(decoded['scheduledTime'], 'بعد العصر');
      expect(decoded['lat'], closeTo(21.4212, 0.0001));
    });

    test('encodes compact SOS payload for weak network fallback', () {
      const profile = EmergencyProfile(
        fullName: 'عبد الله',
        ageYears: 68,
        bloodType: 'O+',
        campaignName: 'حملة النور',
        tentNumber: '402',
        hotelName: 'دار التقوى',
        companionPhone: '+966500000482',
        medicalNote: '',
      );
      final sos = GeoMath.encodeSosSms(
        profile: profile,
        lastLocation: haram,
      );
      expect(sos, 'SOS|عبد الله|21.42250,39.82620|حملة النور');
    });
  });
}
