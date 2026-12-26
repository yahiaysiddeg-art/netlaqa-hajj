import 'package:material_ui/material_ui.dart';

import '../core/geo_math.dart';
import '../services/app_controller.dart';
import '../widgets/compass_radar.dart';

class RadarScreen extends StatelessWidget {
  const RadarScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targets = controller.availableTargets;
    final current = controller.currentTarget;
    final distanceMeters = GeoMath.distanceMeters(
      controller.myLocation,
      current.location,
    );
    final bearingDeg = GeoMath.bearingDegrees(
      controller.myLocation,
      current.location,
    );
    final relativeAngle = GeoMath.relativeArrowDegrees(
      targetBearingDeg: bearingDeg,
      deviceHeadingDeg: controller.deviceHeadingDeg,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('رادار الاتجاه والمسافة', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 2),
        Text(
          'اتبع السهم للوصول مباشرةً للمرافق أو الخيمة بدون زحام الخرائط',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: controller.isFetchingGps
                  ? null
                  : () async {
                      final error = await controller.refreshMyLocation();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error ?? 'تم تحديث موقعك الفعلي عبر GPS',
                          ),
                        ),
                      );
                    },
              icon: controller.isFetchingGps
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 18),
              label: const Text('تحديث موقعي GPS'),
            ),
            FilterChip(
              selected: controller.liveGpsActive,
              avatar: Icon(
                controller.liveGpsActive
                    ? Icons.gps_fixed_rounded
                    : Icons.gps_not_fixed_rounded,
                size: 16,
              ),
              label: Text(
                controller.liveGpsActive ? 'تتبع مباشر نشط' : 'تفعيل التتبع',
              ),
              onSelected: (_) => controller.toggleLiveGps(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final target in targets)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    selected: target.id == current.id,
                    label: Text(target.label),
                    onSelected: (_) => controller.selectTarget(target.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                CompassRadar(
                  relativeAngleDeg: relativeAngle,
                  primaryColor: theme.colorScheme.primary,
                  borderColor: theme.colorScheme.outlineVariant,
                  mutedColor: theme.colorScheme.onSurfaceVariant,
                  centerColor: theme.colorScheme.surface,
                ),
                const SizedBox(height: 14),
                Text(
                  GeoMath.formatDistanceArabic(distanceMeters),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(current.label, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${current.subtitle} • الاتجاه: ${GeoMath.cardinalArabic(bearingDeg)} (${bearingDeg.round()}°)',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                const Divider(),
                Row(
                  children: [
                    Icon(
                      controller.compassSensorActive
                          ? Icons.explore_rounded
                          : Icons.tune_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      controller.compassSensorActive
                          ? 'البوصلة الحقيقية:'
                          : 'ضبط الاتجاه يدوياً:',
                    ),
                    Expanded(
                      child: Slider(
                        value: controller.deviceHeadingDeg,
                        min: 0,
                        max: 359,
                        onChanged: controller.updateHeading,
                      ),
                    ),
                    Text('${controller.deviceHeadingDeg.round()}°'),
                  ],
                ),
                Text(
                  controller.hasLiveGpsFix
                      ? 'المصدر: إشارة GPS حقيقية (${controller.myLocation.lat.toStringAsFixed(4)}, ${controller.myLocation.lng.toStringAsFixed(4)})'
                      : 'اضغط «تحديث موقعي GPS» لالتقاط إحداثياتك الفعلية من الهاتف.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
