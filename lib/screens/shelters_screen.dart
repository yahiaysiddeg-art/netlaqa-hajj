import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/geo_math.dart';
import '../models/app_models.dart';
import '../services/app_controller.dart';

class SheltersScreen extends StatelessWidget {
  const SheltersScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shelters = controller.shelters;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('خيمتي وفندقي', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    'مواقع محفوظة أوفلاين على الهاتف للعودة إليها بلا إنترنت',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _showSaveShelterSheet(context),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('حفظ'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final shelter in shelters) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (shelter.localPhotoPath != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(shelter.localPhotoPath!),
                        height: 130,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Icon(
                        shelter.type == ShelterType.tent
                            ? Icons.holiday_village_outlined
                            : Icons.hotel_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          shelter.name,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        GeoMath.formatDistanceArabic(
                          GeoMath.distanceMeters(
                            controller.myLocation,
                            shelter.location,
                          ),
                        ),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(shelter.campOrDistrict),
                  const SizedBox(height: 4),
                  Text(
                    '🚪 ${shelter.doorOrRoom}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    '📷 ${shelter.photoHint}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الإحداثيات: ${shelter.location.lat.toStringAsFixed(5)}, '
                    '${shelter.location.lng.toStringAsFixed(5)} • محفوظ أوفلاين',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => controller.guideToTarget(shelter.id),
                      icon: const Icon(Icons.navigation_outlined),
                      label: Text(
                        shelter.type == ShelterType.tent
                            ? 'العودة إلى الخيمة بالرادار'
                            : 'العودة إلى الفندق بالرادار',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> _showSaveShelterSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final districtCtrl = TextEditingController();
    final doorCtrl = TextEditingController();
    ShelterType selectedType = ShelterType.tent;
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
                      'حفظ موقعي الحالي أوفلاين',
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final err = await controller.refreshMyLocation();
                        if (!sheetContext.mounted) return;
                        setModalState(() {});
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ?? 'تم التقاط إحداثياتك الفعلية عبر GPS',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.my_location_rounded),
                      label: Text(
                        'التقاط GPS (${controller.myLocation.lat.toStringAsFixed(4)}, ${controller.myLocation.lng.toStringAsFixed(4)})',
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<ShelterType>(
                      segments: const [
                        ButtonSegment(
                          value: ShelterType.tent,
                          label: Text('خيمة / مخيم'),
                        ),
                        ButtonSegment(
                          value: ShelterType.hotel,
                          label: Text('فندق / سكن'),
                        ),
                      ],
                      selected: {selectedType},
                      onSelectionChanged: (set) {
                        setModalState(() => selectedType = set.first);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'الاسم أو الرقم',
                        hintText: 'مثال: خيمة عرفات 118',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: districtCtrl,
                      decoration: const InputDecoration(
                        labelText: 'المربع أو الشارع',
                        hintText: 'مثال: مربع 42 — قرب المسجد',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: doorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'الباب أو رقم الغرفة',
                        hintText: 'مثال: المدخل الغربي — سرير 6',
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
                            label: const Text('تصوير الخيمة'),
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
                        if (nameCtrl.text.trim().isEmpty) return;
                        await controller.saveCurrentLocationAsShelter(
                          name: nameCtrl.text,
                          type: selectedType,
                          campOrDistrict: districtCtrl.text.trim().isEmpty
                              ? 'إحداثيات محفوظة محلياً'
                              : districtCtrl.text,
                          doorOrRoom: doorCtrl.text.trim().isEmpty
                              ? 'موقعك الحالي'
                              : doorCtrl.text,
                          localPhotoPath: pickedPhotoPath,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.offline_pin_outlined),
                      label: const Text('حفظ داخل الهاتف'),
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
