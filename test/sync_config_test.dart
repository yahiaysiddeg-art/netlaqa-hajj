import 'package:flutter_test/flutter_test.dart';
import 'package:netlaqa_hajj/models/app_models.dart';
import 'package:netlaqa_hajj/services/group_sync_service.dart';

void main() {
  group('SyncConfig & GroupSyncService', () {
    test('serializes and restores SyncConfig cleanly', () {
      const config = SyncConfig(
        supabaseUrl: 'https://demo.supabase.co',
        supabaseAnonKey: 'anon-key-example',
        groupCode: 'HJG-900',
        groupName: 'مجموعة النور',
        displayName: 'يحي',
        enabled: true,
      );

      final restored = SyncConfig.fromJson(config.toJson());
      expect(restored.supabaseUrl, 'https://demo.supabase.co');
      expect(restored.groupCode, 'HJG-900');
      expect(restored.displayName, 'يحي');
      expect(restored.isConfigured, isTrue);
      expect(restored.isActive, isTrue);
    });

    test('reports inactive when credentials are missing', () async {
      const config = SyncConfig(enabled: true);
      expect(config.isConfigured, isFalse);
      expect(config.isActive, isFalse);

      final service = SupabaseGroupSyncService();
      final result = await service.syncAll(
        config: config,
        myLocation: const GeoPoint(lat: 21.4225, lng: 39.8262),
        myStatus: 'في طريقي',
        localMeetingPoints: const [],
        localAlerts: const [],
      );
      expect(result.ok, isFalse);
    });
  });
}
