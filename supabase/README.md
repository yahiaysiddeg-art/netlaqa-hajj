# إعداد خادم المزامنة اللحظي (Supabase) لتطبيق «نتلاقى في الحج»

تم تجهيز التطبيق ليعمل **أوفلاين بالكامل** افتراضياً، مع دعم المزامنة اللحظية عبر **Supabase** (خطة مجانية ممتازة لمرحلة الاختبار والإطلاق الأول).

## خطوات التفعيل في 5 دقائق
1. أنشئ مشروعاً جديداً على [Supabase](https://supabase.com).
2. افتح **SQL Editor** والصق محتوى الملف [schema.sql](schema.sql) ثم اضغط **Run**.
3. من **Project Settings → API** انسخ:
   - `Project URL`
   - `anon public key`
4. لديك طريقتان لربطهما بالتطبيق:
   - **من داخل التطبيق مباشرةً:** افتح تبويب **المجموعة** → أيقونة **إعدادات المزامنة** → أدخل الرابط والمفتاح ورمز مجموعتك.
   - **أو عند بناء النسخة النهائية عبر `--dart-define`:**
     ```bash
     flutter build appbundle --release \
       --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
       --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
     ```

## ملاحظة أمنية مهمة
- لا ترفع أبداً مفتاح `service_role` داخل التطبيق أو داخل GitHub — استخدم فقط `anon public key`.
- قبل التوسع لآلاف المستخدمين، يُوصى بتفعيل **Supabase Auth** (تسجيل دخول برقم الهاتف أو Anonymous Auth) وتقييد سياسات RLS بكل مستخدم ومجموعة.
