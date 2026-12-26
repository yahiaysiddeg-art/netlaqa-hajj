# دليل نشر «نتلاقى في الحج» على Google Play وApple App Store

**المطور:** يحي صديق بخيت ابوسارة  
**البريد الإلكتروني للدعم:** `yahiaysiddeg@gmail.com`  
**رقم التواصل:** `+249918378781`

المشروع مبني بـ **Flutter**، لذا نفس الكود يُصدر نسخة **Android** ونسخة **iOS** جاهزة للمتجرين.

## 1. الإعدادات التي تم تجهيزها داخل المشروع
- **المعرّف الموحد (Application ID):** `com.netlaqa.netlaqa_hajj`
- **الاسم الظاهر للمستخدم:** `نتلاقى في الحج` (في [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) و[Info.plist](ios/Runner/Info.plist)).
- **بيانات المطور وسياسة الخصوصية داخل التطبيق:** تم إضافتها في [app_info.dart](lib/core/app_info.dart) و[about_privacy_sheet.dart](lib/widgets/about_privacy_sheet.dart).
- **صلاحيات Android وأوامر الاتصال/الرسائل:** الموقع، الكاميرا، البلوتوث، الإشعارات، `tel` و`sms`.
- **نصوص الخصوصية الإلزامية لـ Apple:** أوصاف واضحة بالعربية لسبب استخدام الموقع والكاميرا والصور والبلوتوث.

## 2. متطلبات النشر على Google Play (Android)
1. **حساب Google Play Console:** رسوم مرة واحدة (**\$25**).
2. **ملف التوقيع (Upload Keystore):** إنشاء مفتاح رفع خاص بك وحفظه بأمان (`key.jks` + `key.properties`) قبل بناء الإصدار النهائي.
3. **إنشاء الحزمة:**
   ```bash
   flutter build appbundle --release
   ```
   سيُنتج الملف `build/app/outputs/bundle/release/app-release.aab` لرفعه على Google Play.
4. **متطلبات القبول:**
   - أيقونة التطبيق (`512×512`) + لقطات شاشة عربية + صورة Banner (`1024×500`).
   - رابط **سياسة الخصوصية (Privacy Policy)** توضّح أن مشاركة الموقع مؤقتة وللمجموعة فقط.
   - تعبئة نموذج **أمان البيانات (Data Safety)** وتوضيح استخدام الموقع والكاميرا والبلوتوث.
   - للحسابات الشخصية الجديدة: يطلب Google Play عادةً اختباراً مغلقاً مع مجموعة مختبرين (12 مختبراً لمدة 14 يوماً) قبل الإطلاق العام.

## 3. متطلبات النشر على Apple App Store (iOS)
1. **حساب Apple Developer Program:** اشتراك سنوي (**\$99/سنة**).
2. **بناء نسخة iOS:** يتطلب بيئة **macOS + Xcode** (أو خدمة بناء سحابية مثل **Codemagic** أو **GitHub Actions macOS** إذا لم يتوفر جهاز Mac):
   ```bash
   flutter build ipa --release
   ```
3. **الرفع والمراجعة:** عبر **TestFlight** ثم الإرسال للمراجعة في **App Store Connect**.
4. **نقاط مهمة لتجنّب الرفض من Apple:**
   - التأكد من أن زر **SOS** لا يدّعي الاتصال الرسمي بالطوارئ (911/999) بدلاً من التطبيق الافتراضي؛ وظيفته مساعدة ومشاركة موقع مع المجموعة.
   - توفير رابط **سياسة الخصوصية** ونموذج **App Privacy**، وشرح استخدام الموقع والبلوتوث في ملاحظات المراجع (Review Notes).
   - إذا أضفت تسجيل دخول/حسابات لاحقاً، يجب توفير خيار **حذف الحساب** داخل التطبيق.

## 4. خطوات سريعة قبل الرفع الأول
- [x] استبدال أيقونة Flutter الافتراضية بأيقونة **«تحية الكعبة»** ([netlaqa_kaaba_icon.svg](assets/icon/netlaqa_kaaba_icon.svg) و[1024×1024](assets/icon/netlaqa_kaaba_icon_1024.png)) وتثبيتها في جميع مقاسات **Android** و**iOS**.
- [x] إضافة شاشة **سياسة الخصوصية والموافقة على مشاركة الموقع** داخل التطبيق، وصفحة [privacy_policy.html](docs/privacy_policy.html) الجاهزة للاستضافة كرابط للمتجرين.
- [x] ربط الحساسات الفعلية (`geolocator`, `flutter_compass`, `image_picker`, `url_launcher`, `shared_preferences`).
- [x] إضافة خادم المزامنة اللحظية **Supabase** ([schema.sql](supabase/schema.sql) + [group_sync_service.dart](lib/services/group_sync_service.dart) + [sync_settings_sheet.dart](lib/widgets/sync_settings_sheet.dart)).
- [x] تجهيز التوقيع الرسمي وبناء `.aab` ([build.gradle.kts](android/app/build.gradle.kts)، [create_release_keystore.sh](scripts/create_release_keystore.sh)، [build_play_aab.sh](scripts/build_play_aab.sh)، و[key.properties.example](android/key.properties.example)).
- [x] تجهيز نشر صفحة سياسة الخصوصية تلقائياً عبر **GitHub Pages** ([pages.yml](.github/workflows/pages.yml) و[docs/index.html](docs/index.html)).
- [x] إنشاء نسخة تجريبية لنظام Android ([app-release.apk](build/app/outputs/flutter-apk/app-release.apk) — 51.2MB، موقّعة بمفتاح تجريبي). يتبقى إنشاء مفتاح التوقيع الرسمي على جهازك (`./scripts/create_release_keystore.sh`) ثم تشغيل `./scripts/build_play_aab.sh` للرفع إلى Google Play.
