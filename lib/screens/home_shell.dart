import 'package:material_ui/material_ui.dart';

import '../services/app_controller.dart';
import '../widgets/about_privacy_sheet.dart';
import 'emergency_screen.dart';
import 'group_alerts_screen.dart';
import 'meeting_point_screen.dart';
import 'radar_screen.dart';
import 'shelters_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screens = [
      MeetingPointScreen(controller: controller),
      RadarScreen(controller: controller),
      SheltersScreen(controller: controller),
      GroupAlertsScreen(controller: controller),
      EmergencyScreen(controller: controller),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('نتلاقى في الحج'),
            Text(
              'مجموعة ${AppController.groupName} • GPS كل ${controller.gpsIntervalSeconds} ث',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: controller.offlineMode
                ? 'وضع الأوفلاين نشط'
                : 'الاتصال الخفيف نشط',
            onPressed: controller.toggleOfflineMode,
            icon: Icon(
              controller.offlineMode
                  ? Icons.cloud_off_outlined
                  : Icons.wifi_tethering_outlined,
              color: controller.offlineMode
                  ? const Color(0xFFB54708)
                  : theme.colorScheme.primary,
            ),
          ),
          IconButton(
            tooltip: 'توفير البطارية',
            onPressed: controller.toggleBatterySaver,
            icon: Icon(
              controller.batterySaverMode
                  ? Icons.battery_saver
                  : Icons.battery_full_outlined,
              color: controller.batterySaverMode
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'وضع كبار السن',
            onPressed: controller.toggleElderlyMode,
            icon: Icon(
              Icons.text_fields_rounded,
              color: controller.elderlyMode
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'عن التطبيق والمطور وسياسة الخصوصية',
            onPressed: () => AboutPrivacySheet.show(context),
            icon: Icon(
              Icons.info_outline_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (controller.offlineMode)
            Container(
              width: double.infinity,
              color: const Color(0xFFFEF0C7),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: const Text(
                'وضع الأوفلاين الكامل: تُحفظ نقاط اللقاء وتُجهَّز عبر SMS والبلوتوث القريب.',
                style: TextStyle(
                  color: Color(0xFF7A2E0E),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: controller.activeTabIndex,
              children: screens,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.activeTabIndex,
        onDestinationSelected: controller.setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place),
            label: 'اللقاء',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'الرادار',
          ),
          NavigationDestination(
            icon: Icon(Icons.holiday_village_outlined),
            selectedIcon: Icon(Icons.holiday_village),
            label: 'مكاني',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'المجموعة',
          ),
          NavigationDestination(
            icon: Icon(Icons.sos_outlined),
            selectedIcon: Icon(Icons.sos),
            label: 'طوارئ',
          ),
        ],
      ),
    );
  }
}
