import 'package:material_ui/material_ui.dart';

import '../services/app_controller.dart';

/// Modal sheet letting the pilgrim or campaign organizer configure optional
/// live group sync via Supabase without rebuilding the app.
class SyncSettingsSheet extends StatefulWidget {
  const SyncSettingsSheet({super.key, required this.controller});

  final AppController controller;

  static Future<void> show(BuildContext context, AppController controller) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SyncSettingsSheet(controller: controller),
    );
  }

  @override
  State<SyncSettingsSheet> createState() => _SyncSettingsSheetState();
}

class _SyncSettingsSheetState extends State<SyncSettingsSheet> {
  late final TextEditingController _urlCtrl;
  late final TextEditingController _keyCtrl;
  late final TextEditingController _groupCodeCtrl;
  late final TextEditingController _groupNameCtrl;
  late final TextEditingController _displayNameCtrl;
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    final cfg = widget.controller.syncConfig;
    _urlCtrl = TextEditingController(text: cfg.supabaseUrl);
    _keyCtrl = TextEditingController(text: cfg.supabaseAnonKey);
    _groupCodeCtrl = TextEditingController(text: cfg.groupCode);
    _groupNameCtrl = TextEditingController(text: cfg.groupName);
    _displayNameCtrl = TextEditingController(text: cfg.displayName);
    _enabled = cfg.enabled;
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _groupCodeCtrl.dispose();
    _groupNameCtrl.dispose();
    _displayNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'إعدادات المزامنة اللحظية (Supabase)',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'يعمل التطبيق أوفلاين افتراضياً. لتحديث مواقع أعضاء المجموعة لحظياً بين الهواتف، أدخل بيانات مشروع Supabase (أو اتركه متوقفاً).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفعيل المزامنة السحابية'),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _groupNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم المجموعة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _groupCodeCtrl,
                decoration: const InputDecoration(
                  labelText: 'رمز المجموعة المشترك',
                  hintText: 'مثال: HJG-482',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _displayNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسمك داخل المجموعة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _urlCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'Supabase Project URL',
                  hintText: 'https://xxxx.supabase.co',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _keyCtrl,
                textDirection: TextDirection.ltr,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Supabase Anon Key',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  final next = widget.controller.syncConfig.copyWith(
                    supabaseUrl: _urlCtrl.text.trim(),
                    supabaseAnonKey: _keyCtrl.text.trim(),
                    groupCode: _groupCodeCtrl.text.trim().isEmpty
                        ? 'HJG-482'
                        : _groupCodeCtrl.text.trim().toUpperCase(),
                    groupName: _groupNameCtrl.text.trim().isEmpty
                        ? 'مجموعة حج'
                        : _groupNameCtrl.text.trim(),
                    displayName: _displayNameCtrl.text.trim().isEmpty
                        ? 'أنت'
                        : _displayNameCtrl.text.trim(),
                    enabled: _enabled,
                  );
                  await widget.controller.updateSyncConfig(next);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  if (next.isActive) {
                    final msg = await widget.controller.syncNow();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(msg)));
                  }
                },
                icon: const Icon(Icons.cloud_done_outlined),
                label: const Text('حفظ الإعدادات'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
