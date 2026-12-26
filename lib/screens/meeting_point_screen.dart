import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/geo_math.dart';
import '../models/app_models.dart';
import '../services/app_controller.dart';

class MeetingPointScreen extends StatelessWidget {
  const MeetingPointScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = controller.meetingPoints;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('نقاط الالتقاء', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    'بطاقة واضحة بالمعلم والصورة والوقت — محفوظة على الهاتف',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _showAddMeetingSheet(context),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('جديدة'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final point in points) ...[
          _MeetingPointCard(
            point: point,
            myLocation: controller.myLocation,
            onGuideTap: () => controller.guideToTarget(point.id),
            onCopySmsTap: () async {
              final payload = GeoMath.encodeMeetingSms(point);
              await Clipboard.setData(ClipboardData(text: payload));
              final launched = await controller.sendMeetingSms(point);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    launched
                        ? 'تم فتح تطبيق الرسائل بنقطة اللقاء'
                        : 'تم نسخ رسالة اللقاء المضغوطة: $payload',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> _showAddMeetingSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final landmarkCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? pickedPhotoPath;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'إضافة نقطة التقاء جديدة',
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'المكان أو رقم الباب',
                        hintText: 'مثال: باب الملك عبد العزيز (رقم 1)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: landmarkCtrl,
                      decoration: const InputDecoration(
                        labelText: 'المعلم المميز القريب',
                        hintText: 'مثال: بجانب برادات المياه يمين المدخل',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: timeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'وقت اللقاء',
                        hintText: 'مثال: بعد صلاة المغرب بـ 10 دقائق',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'ملاحظة اختيارية',
                        hintText: 'مثال: سنقف عند الظل',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final path = await controller.pickPhoto(
                                fromCamera: true,
                              );
                              if (path != null && sheetContext.mounted) {
                                setModalState(() => pickedPhotoPath = path);
                              }
                            },
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: const Text('تصوير المعلم'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final path = await controller.pickPhoto(
                                fromCamera: false,
                              );
                              if (path != null && sheetContext.mounted) {
                                setModalState(() => pickedPhotoPath = path);
                              }
                            },
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('من المعرض'),
                          ),
                        ),
                      ],
                    ),
                    if (pickedPhotoPath != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(pickedPhotoPath!),
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty ||
                            landmarkCtrl.text.trim().isEmpty ||
                            timeCtrl.text.trim().isEmpty) {
                          return;
                        }
                        await controller.addMeetingPoint(
                          title: titleCtrl.text,
                          landmark: landmarkCtrl.text,
                          scheduledTime: timeCtrl.text,
                          note: noteCtrl.text,
                          localPhotoPath: pickedPhotoPath,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('حفظ ومشاركة مع المجموعة'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MeetingPointCard extends StatelessWidget {
  const _MeetingPointCard({
    required this.point,
    required this.myLocation,
    required this.onGuideTap,
    required this.onCopySmsTap,
  });

  final MeetingPoint point;
  final GeoPoint myLocation;
  final VoidCallback onGuideTap;
  final VoidCallback onCopySmsTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final distance = GeoMath.distanceMeters(myLocation, point.location);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (point.localPhotoPath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(point.localPhotoPath!),
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(point.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        point.landmark,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(GeoMath.formatDistanceArabic(distance)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _InfoBadge(icon: Icons.schedule, label: point.scheduledTime),
                _InfoBadge(
                  icon: Icons.photo_camera_outlined,
                  label: point.photoHint,
                ),
                if (point.pendingSync)
                  const _InfoBadge(
                    icon: Icons.cloud_off_outlined,
                    label: 'بانتظار الشبكة',
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${point.note} • أنشأها: ${point.createdBy}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onGuideTap,
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('وجّهني بالرادار'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onCopySmsTap,
                  icon: const Icon(Icons.sms_outlined),
                  label: const Text('SMS'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colorScheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
