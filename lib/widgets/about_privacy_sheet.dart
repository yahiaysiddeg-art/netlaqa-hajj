import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_info.dart';

/// Displays developer attribution, app version, and the privacy & location
/// sharing disclosure required by Google Play and Apple App Store reviews.
class AboutPrivacySheet extends StatelessWidget {
  const AboutPrivacySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AboutPrivacySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.place_rounded,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppInfo.appNameAr,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'الإصدار ${AppInfo.version} • ${AppInfo.packageId}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مطور التطبيق',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppInfo.developerNameAr,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            _ContactRow(
                              icon: Icons.email_outlined,
                              value: AppInfo.supportEmail,
                              onCopy: () {
                                Clipboard.setData(
                                  const ClipboardData(
                                    text: AppInfo.supportEmail,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ البريد الإلكتروني'),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 4),
                            _ContactRow(
                              icon: Icons.phone_outlined,
                              value: AppInfo.supportPhone,
                              onCopy: () {
                                Clipboard.setData(
                                  const ClipboardData(
                                    text: AppInfo.supportPhone,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ رقم التواصل'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'سياسة الخصوصية ومشاركة الموقع',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const _PolicyItem(
                icon: Icons.location_on_outlined,
                text:
                    'يُستخدم الموقع الجغرافي فقط أثناء استخدام التطبيق لتوجيهك نحو نقطة الالتقاء والمرافقين وحفظ موقع الخيمة أو الفندق داخل هاتفك.',
              ),
              const _PolicyItem(
                icon: Icons.timer_outlined,
                text:
                    'مشاركة الموقع مؤقتة وتقتصر على أعضاء مجموعتك الخاصة، ولا تُباع أو تُشارك مع أي جهة إعلانية.',
              ),
              const _PolicyItem(
                icon: Icons.photo_camera_outlined,
                text:
                    'تُستخدم الكاميرا والبلوتوث فقط لالتقاط صور المعالم القريبة أو اكتشاف المرافقين القريبين عند ضعف الشبكة.',
              ),
              const _PolicyItem(
                icon: Icons.sos_outlined,
                text:
                    'تنويه: زر الطوارئ (SOS) يساعد في تجهيز رسالة موقع لأفراد مجموعتك، ولا يُعد بديلاً عن الاتصال بأرقام الطوارئ الرسمية.',
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  '© ${AppInfo.copyrightYear} ${AppInfo.developerNameAr} — جميع الحقوق محفوظة',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicyItem extends StatelessWidget {
  const _PolicyItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.value,
    required this.onCopy,
  });

  final IconData icon;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onCopy,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 15, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Icon(
              Icons.copy_rounded,
              size: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
