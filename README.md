# نتلاقى في الحج (Netlaqa fi Al-Hajj)

**المطور:** يحي صديق بخيت ابوسارة  
**البريد الإلكتروني:** `yahiaysiddeg@gmail.com`  
**الهاتف:** `+249918378781`  
**المعرّف:** `com.netlaqa.netlaqa_hajj`

تطبيق Flutter (Android & iOS) مخصّص **للحجاج** لمعالجة تحدي الالتقاء بالمرافقين والعودة للخيمة أو الفندق وسط الزحام وضعف الإنترنت.

## المزايا المبنية في النواة الأساسية
1. **نقاط الالتقاء (`MeetingPointScreen`)**: بطاقات واضحة بالمعلم القريب، الوصف البصري/الصورة، والوقت، مع توليد رسالة **SMS مضغوطة** (`NTQ|...`) عند ضعف الشبكة.
2. **رادار الاتجاه والمسافة (`RadarScreen` + `CompassRadar`)**: سهم اتجاه بسيط ومسافة بالأمتار نحو أي مرافق أو خيمة أو نقطة لقاء.
3. **خيمتي وفندقي أوفلاين (`SheltersScreen`)**: حفظ إحداثيات وتفاصيل الخيمة والفندق محلياً والعودة إليها عبر الرادار دون إنترنت.
4. **المجموعة وتنبيهات الحملة (`GroupAlertsScreen`)**: رمز دعوة قصير (`HJG-482`)، رسائل حالة بضغطة زر، تنبيهات الصلاة وتحرك الحافلات، وعرض بطارية وقناة اتصال كل مرافق.
5. **الطوارئ وكبار السن (`EmergencyScreen`)**: زر **SOS** كبير، وضع تكبير الخط وتباين كبار السن، و**بطاقة مساعدة التائه بـ 6 لغات** (العربية، الإنجليزية، الأردية، الإندونيسية، الفرنسية، التركية).

## هيكل المشروع
```text
lib/
├── core/geo_math.dart               # Haversine, Bearing, Relative Arrow, SMS codec
├── models/app_models.dart           # Domain models + JSON serialization + 6-language copy
├── theme/app_theme.dart             # Haram emerald/sand Material 3 theme + Elderly scaling
├── services/offline_store.dart      # Offline persistence abstraction + realistic seeded data
├── services/app_controller.dart     # Centralized state controller
├── widgets/compass_radar.dart       # CustomPainter directional radar
└── screens/                         # HomeShell + 5 core RTL screens
```

## التشغيل والاختبار
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## الإضافات المقترحة للربط الميداني (المرحلة التالية)
- `geolocator`: قراءة موقع GPS الفعلي مع تحكم ديناميكي بدقة التحديث لتوفير البطارية.
- `flutter_compass`: ربط `deviceHeadingDeg` مباشرةً بحساس البوصلة.
- `image_picker`: إرفاق صورة حقيقية لنقطة الالتقاء أو رقم الخيمة.
- `hive` أو `sqflite`: استبدال `SeededOfflineStore` بتخزين دائم على الجهاز.
- `flutter_blue_plus`: بث رسائل قصيرة وموقع الأعضاء القريبين عبر البلوتوث عند انقطاع الإنترنت.
- `url_launcher`: تشغيل الاتصال الهاتفي وتطبيق الرسائل القصيرة (`sms:`) مباشرةً.
