import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/app_controller.dart';
import 'services/device_services.dart';
import 'services/group_sync_service.dart';
import 'services/offline_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(
    store: PrefsOfflineStore(),
    deviceServices: DeviceServicesBundle.platform(),
    syncService: SupabaseGroupSyncService(),
  );
  runApp(NetlaqaHajjApp(controller: controller));
}

class NetlaqaHajjApp extends StatefulWidget {
  const NetlaqaHajjApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<NetlaqaHajjApp> createState() => _NetlaqaHajjAppState();
}

class _NetlaqaHajjAppState extends State<NetlaqaHajjApp> {
  @override
  void initState() {
    super.initState();
    widget.controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'نتلاقى في الحج',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildLightTheme(
            elderlyMode: widget.controller.elderlyMode,
          ),
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: widget.controller.isInitialized
              ? HomeShell(controller: widget.controller)
              : const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
        );
      },
    );
  }
}
