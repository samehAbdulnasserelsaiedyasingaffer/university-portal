# بوابة القسم الجامعية — CMS v2

نسخة عربية RTL قابلة للنشر على Vercel، مع محتوى ديناميكي من Supabase ولوحة إدارة خاصة بمدير واحد.

## ما الذي يعمل في هذه النسخة؟
- موقع عام للطلاب دون تسجيل دخول.
- لوحة إدارة في `/admin.html`.
- تسجيل دخول المدير عبر Supabase Auth (بريد + كلمة مرور).
- إدارة الإعلانات، الجدول، الامتحانات، روابط الملفات، والأسئلة الشائعة.
- نشر/إخفاء/تعديل/حذف العناصر.
- تحديث مباشر للموقع عبر Supabase Realtime.
- حماية الكتابة باستخدام Row Level Security (RLS).

## إعداد Supabase (مرة واحدة)
1. أنشئ مشروعاً جديداً من https://supabase.com/ .
2. افتح SQL Editor والصق محتوى `supabase-schema.sql` ثم نفّذه.
3. من Authentication > Providers تأكد أن Email مفعّل.
4. من Authentication > Users أنشئ مستخدم المدير بنفسك (Add user / Create new user). لا تفعّل التسجيل العام للمستخدمين.
5. انسخ UUID لحساب المدير من قائمة Users.
6. نفّذ في SQL Editor، بعد استبدال القيمة بالـ UUID الحقيقي:
   ```sql
   insert into public.app_admins (user_id) values ('UUID-هنا');
   ```
7. من Project Settings > API انسخ Project URL و anon/publishable key.
8. افتح `config.js` وضع القيم مكان `YOUR-PROJECT` و`YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY`.

**مهم:** لا تضع `service_role` أو أي secret key في `config.js` أو في أي ملف يرفع إلى Vercel. المفتاح العام anon/publishable مصمم للاستخدام في المتصفح، وتعتمد الحماية على RLS.

## النشر على Vercel
1. ارفع مجلد المشروع إلى GitHub (بعد تعبئة config.js، أو استخدم متغيرات بناء مناسبة إذا طورت طريقة تحميل الإعدادات لاحقاً).
2. افتح https://vercel.com/ واختر Add New Project ثم Import Git Repository.
3. إعدادات البناء: Framework Preset = Other، Build Command فارغ، Output Directory = `.`.
4. Deploy. سيعطيك Vercel رابطاً ثابتاً مثل `your-project.vercel.app`.
5. استخدم `your-project.vercel.app/admin.html` للدخول إلى لوحة الإدارة.

## اختبار التشغيل محلياً
لا تفتح الموقع باستخدام `file://`؛ شغّله عبر خادم محلي، مثلاً:
```bash
python3 -m http.server 8000
```
ثم افتح `http://localhost:8000`.

## إدخال البيانات أول مرة
بعد الإعداد، سجّل الدخول إلى `/admin.html` وأضف الإعلانات والامتحانات والجدول والروابط. العناصر الجديدة منشورة افتراضياً؛ يمكنك إلغاء تحديد «نشر للطلاب» لحفظها كمسودة.

## ملاحظات مهمة قبل الاستخدام الفعلي
- لا توجد بيانات حقيقية أو رسمية مضمنة؛ أضف المواعيد المعتمدة بنفسك.
- روابط الملفات تُدار كروابط خارجية (مثل Google Drive) في هذه النسخة؛ رفع الملفات مباشرة إلى Supabase Storage خطوة تطوير لاحقة.
- صفحة الأسئلة الشائعة لإدارة الأسئلة والأجوبة المنشورة؛ نموذج استقبال أسئلة الطلاب غير مفعّل بعد.
- إعدادات Supabase وVercel لا يمكن إتمامها من داخل الملفات وحدها؛ يجب ربط المشروع بحساباتك وإنشاء حساب المدير وإدخال مفاتيح مشروعك.
