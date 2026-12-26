import 'package:material_ui/material_ui.dart';

import '../models/app_models.dart';
import '../services/app_controller.dart';
import '../widgets/sync_settings_sheet.dart';

class GroupAlertsScreen extends StatelessWidget {
  const GroupAlertsScreen({super.key, required this.controller});

  final AppController controller;

  static const List<String> _quickStatuses = [
    'وصلت نقطة اللقاء',
    'في طريقي',
    'تأخرت قليلاً',
    'أحتاج راحة',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = controller.syncConfig.groupCode;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المجموعة والتنبيهات',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'تنتهي مشاركة الموقع تلقائياً بعد انتهاء أيام الحج',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Chip(
              avatar: const Icon(Icons.qr_code_2, size: 18),
              label: Text(code),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: controller.isSyncing
                  ? null
                  : () async {
                      final msg = await controller.syncNow();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(msg)));
                    },
              icon: controller.isSyncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded, size: 18),
              label: const Text('مزامنة الآن'),
            ),
            OutlinedButton.icon(
              onPressed: () => SyncSettingsSheet.show(context, controller),
              icon: const Icon(Icons.cloud_outlined, size: 18),
              label: Text(
                controller.syncConfig.isActive
                    ? 'السحابة متصلة'
                    : 'إعدادات المزامنة',
              ),
            ),
          ],
        ),
        if (controller.lastSyncStatus != null) ...[
          const SizedBox(height: 6),
          Text(
            controller.lastSyncStatus!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'حالتي السريعة (بضغطة زر للمجموعة)',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final status in _quickStatuses)
                      ChoiceChip(
                        selected: controller.myQuickStatus == status,
                        label: Text(status),
                        onSelected: (_) {
                          controller.sendQuickStatus(status);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم تحديث حالتك إلى: $status'),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'أعضاء المجموعة (${controller.companions.length})',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final member in controller.companions) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(member.name.characters.first),
              ),
              title: Text(member.name),
              subtitle: Text(
                '${member.statusLabel} • ${member.channel.labelAr} • ${member.lastSeenLabel}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${member.batteryPercent}%'),
                  const SizedBox(width: 4),
                  const Icon(Icons.battery_std, size: 18),
                  IconButton(
                    tooltip: 'توجيه بالرادار',
                    icon: const Icon(Icons.explore_outlined),
                    onPressed: () => controller.guideToTarget(member.id),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 10),
        Text(
          'تنبيهات الصلاة وتحرك الحملة',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final alert in controller.alerts) ...[
          Card(
            child: ListTile(
              leading: Icon(
                _alertIcon(alert.kind),
                color: alert.kind == AlertKind.emergency
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
              title: Text(alert.title),
              subtitle: Text(alert.body),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(alert.timeLabel, style: theme.textTheme.bodySmall),
                  if (alert.queuedOffline)
                    const Text(
                      'مؤجل أوفلاين',
                      style: TextStyle(fontSize: 11),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  IconData _alertIcon(AlertKind kind) => switch (kind) {
    AlertKind.prayer => Icons.mosque_outlined,
    AlertKind.campaignMovement => Icons.directions_bus_outlined,
    AlertKind.checkIn => Icons.check_circle_outline,
    AlertKind.emergency => Icons.warning_amber_rounded,
  };
}
