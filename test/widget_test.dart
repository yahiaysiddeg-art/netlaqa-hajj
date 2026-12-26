import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netlaqa_hajj/main.dart';
import 'package:netlaqa_hajj/screens/group_alerts_screen.dart';
import 'package:netlaqa_hajj/services/app_controller.dart';
import 'package:netlaqa_hajj/services/offline_store.dart';

void main() {
  testWidgets('navigates across all five RTL Hajj screens and switches language', (
    tester,
  ) async {
    final controller = AppController(store: SeededOfflineStore());
    await tester.pumpWidget(NetlaqaHajjApp(controller: controller));
    await tester.pumpAndSettle();

    // Home starts on Meeting Points tab
    expect(find.text('نتلاقى في الحج'), findsOneWidget);
    expect(find.text('نقاط الالتقاء'), findsOneWidget);
    expect(find.text('باب الملك فهد (رقم 79)'), findsOneWidget);

    // Jump to Radar via button on meeting point card
    await tester.tap(find.text('وجّهني بالرادار').first);
    await tester.pumpAndSettle();
    expect(find.text('رادار الاتجاه والمسافة'), findsOneWidget);

    // Switch to Shelters tab
    await tester.tap(find.text('مكاني'));
    await tester.pumpAndSettle();
    expect(find.text('خيمتي وفندقي'), findsOneWidget);
    expect(find.text('خيمة منى (402/ب)'), findsOneWidget);

    // Switch to Group & Alerts tab and send quick status
    await tester.tap(find.text('المجموعة'));
    await tester.pumpAndSettle();
    expect(find.text('المجموعة والتنبيهات'), findsOneWidget);
    await tester.tap(find.text('وصلت نقطة اللقاء'));
    await tester.pumpAndSettle();
    expect(controller.myQuickStatus, 'وصلت نقطة اللقاء');
    await tester.scrollUntilVisible(
      find.text('أنت: وصلت نقطة اللقاء'),
      200,
      scrollable: find.descendant(
        of: find.byType(GroupAlertsScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('أنت: وصلت نقطة اللقاء'), findsOneWidget);

    // Switch to Emergency tab and change help card language to English
    await tester.tap(find.text('طوارئ'));
    await tester.pumpAndSettle();
    expect(find.text('أحتاج مساعدة — حاج تائه'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('I Need Help — Lost Pilgrim'), findsOneWidget);

    // Open About, Developer & Privacy Policy sheet from AppBar
    await tester.tap(find.byTooltip('عن التطبيق والمطور وسياسة الخصوصية'));
    await tester.pumpAndSettle();
    expect(find.text('يحي صديق بخيت ابوسارة'), findsOneWidget);
    expect(find.text('yahiaysiddeg@gmail.com'), findsOneWidget);
    expect(find.text('+249918378781'), findsOneWidget);
    expect(find.text('سياسة الخصوصية ومشاركة الموقع'), findsOneWidget);
  });
}
