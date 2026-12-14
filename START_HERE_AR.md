# ابدأ هنا - MediTrack

هذا دليل مبسّط لتشغيل مشروع MediTrack وتجهيزه. التطبيق ينظم الأدوية والمواعيد
والملفات الطبية، ويبحث في بيانات ملصقات الأدوية من OpenFDA. لا يقدم تشخيصاً أو
وصفة طبية.

## 1. ما الذي تحتاجه؟

- Flutter وDart.
- Visual Studio Code مع إضافات Flutter وDart.
- Google Chrome لتجربة نسخة الويب دون محاكي أندرويد.
- حساب ومشروع Firebase لتشغيل تسجيل الدخول وقاعدة البيانات ورفع الملفات.
- لبناء نسخة أندرويد: Android SDK وJava 17. لا تحتاج إلى محاكي لتجربة الويب.
- Node.js وnpm وFirebase CLI فقط إذا أردت نشر قواعد الأمان من سطر الأوامر.

## 2. افتح المشروع وشغّله على الويب

افتح مجلد المشروع في VS Code، ثم افتح Terminal داخل المجلد ونفّذ:

```shell
flutter pub get
flutter run -d chrome
```

قبل إعداد Firebase ستظهر شاشة تشرح أن إعداد Firebase مطلوب. هذا مقصود؛ لا توجد
مفاتيح أو بيانات Firebase وهمية في المشروع.

## 3. أنشئ مشروع Firebase الخاص بك

1. افتح [Firebase Console](https://console.firebase.google.com/) وأنشئ مشروعاً.
2. من **Authentication → Sign-in method** فعّل **Email/Password**.
3. أنشئ قاعدة **Cloud Firestore**.
4. أنشئ/فعّل **Cloud Storage**.
5. ثبّت Firebase CLI وسجّل الدخول إذا أردت نشر القواعد آلياً:

   ```shell
   npm install -g firebase-tools
   firebase login
   ```

6. ثبّت FlutterFire CLI من داخل Terminal:

   ```shell
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android,web
   ```

7. اختر مشروع Firebase الذي أنشأته. سجّل تطبيق Android بالمعرّف
   `com.example.meditrack`، وسجّل تطبيق Web. سيُنشئ الأمر الملف
   `lib/firebase_options.dart` ويستبدل الملف المؤقت الموجود.
8. لا تكتب مفاتيح عشوائية ولا تنشئ إعدادات Firebase بنفسك. استخدم الملف الذي
   يولّده FlutterFire CLI.

## 4. انشر قواعد حماية بيانات المستخدمين

من مجلد المشروع نفّذ:

```shell
firebase use --add
firebase deploy --only firestore:rules,storage
```

اختر مشروع Firebase الصحيح عند السؤال. أو انسخ محتوى `firestore.rules` إلى
تبويب **Firestore Rules** ومحتوى `storage.rules` إلى تبويب **Storage Rules** في
Firebase Console ثم انشرهما.

القواعد تمنع المستخدم من قراءة أو تعديل بيانات مستخدم آخر، وتمنع رفع ملف أكبر
من 20 ميغابايت.

## 5. أعد تشغيل التطبيق

بعد إعداد Firebase ونشر القواعد:

```shell
flutter pub get
flutter run -d chrome
```

لتشغيله على هاتف Android موصول بالحاسوب (أو محاكي اختياري):

```shell
flutter run -d android
```

## 6. ما الذي يعمل على كل منصة؟

- **Android:** تسجيل الدخول والبيانات والملفات بعد إعداد Firebase، وتذكير محلي
  يومي للأدوية بعد السماح بالإشعارات.
- **Web/Chrome:** تسجيل الدخول والبيانات والملفات بعد إعداد Firebase، والبحث
  المباشر في OpenFDA. الإشعارات المحلية غير مدعومة في الويب ولذلك تُعطّل بأمان.
- رفع الملفات يعمل باستخدام بيانات الملف في الذاكرة؛ لا يعتمد على مسار ملف
  خاص بنظام Android، ولذلك يدعم الويب أيضاً.

قد يؤخر Android الإشعار بسبب إعدادات توفير الطاقة؛ التذكير يستخدم جدولة غير
دقيقة ولا يطلب إذن المنبه الدقيق.

## 7. الأوامر المفيدة

```shell
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

## 8. أين توجد أجزاء المشروع؟

- `lib/screens/` الشاشات والتنقل.
- `lib/models/` نماذج البيانات.
- `lib/services/` Firebase وOpenFDA والإشعارات.
- `lib/providers/` إدارة حالة البحث باستخدام Provider.
- `lib/widgets/` عناصر واجهة مشتركة.
- `firestore.rules` و`storage.rules` حماية بيانات Firebase.

## تنبيه طبي

معلومات OpenFDA عامة وقد لا تكون كاملة أو مناسبة لحالتك. لا تبدأ دواءً ولا
توقفه ولا تغيّر جرعته بناءً على التطبيق. استشر الطبيب أو الصيدلي.
