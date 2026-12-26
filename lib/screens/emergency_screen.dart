import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_models.dart';
import '../services/app_controller.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = controller.emergencyProfile;
    final copy = kHelpCardTranslations[controller.selectedHelpLanguage]!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: theme.colorScheme.error,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Icon(Icons.sos_rounded, color: Colors.white, size: 42),
                const SizedBox(height: 6),
                Text(
                  'زر الطوارئ السريع لكبار السن',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'يرسل آخر موقع معروف + رسالة نصية احتياطية SMS لكل أعضاء المجموعة',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: theme.colorScheme.error,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      await controller.refreshMyLocation();
                      final sms = controller.triggerSosAlert();
                      await Clipboard.setData(ClipboardData(text: sms));
                      final launched = await controller.sendSosSms(sms);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            launched
                                ? 'تم فتح تطبيق الرسائل بنداء SOS والموقع'
                                : 'تم تفعيل SOS ونسخ رسالة الموقع: $sms',
                          ),
                        ),
                      );
                    },
                    child: const Text('أنا تائه — أرسل موقعي واطلب المساعدة'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'بطاقة مساعدة التائه متعددة اللغات',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'اختر اللغة وأظهر هذه البطاقة لأقرب متطوع أو رجل أمن:',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final lang in HelpCardLanguage.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    selected: controller.selectedHelpLanguage == lang,
                    label: Text(kHelpCardTranslations[lang]!.chipLabel),
                    onSelected: (_) => controller.selectHelpLanguage(lang),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: copy.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: theme.colorScheme.primary,
                width: 1.6,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    copy.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(copy.subtitle, style: theme.textTheme.bodySmall),
                  const Divider(height: 22),
                  _HelpField(
                    label: copy.nameLabel,
                    value: '${profile.fullName} (${profile.ageYears})',
                  ),
                  _HelpField(label: copy.bloodLabel, value: profile.bloodType),
                  _HelpField(
                    label: copy.campaignLabel,
                    value: '${profile.campaignName} — ${profile.tentNumber}',
                  ),
                  _HelpField(label: copy.hotelLabel, value: profile.hotelName),
                  _HelpField(
                    label: copy.medicalLabel,
                    value: profile.medicalNote,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: profile.companionPhone),
                      );
                      final launched = await controller.callCompanion();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            launched
                                ? 'جارٍ الاتصال بالمرافق: ${profile.companionPhone}'
                                : 'رقم المرافق: ${profile.companionPhone} (تم النسخ)',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.phone_in_talk_outlined),
                    label: Text(
                      '${copy.callButton}: ${profile.companionPhone}',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HelpField extends StatelessWidget {
  const _HelpField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
