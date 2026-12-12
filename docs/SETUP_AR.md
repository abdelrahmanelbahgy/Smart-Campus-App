# ملاحظة النسخة الحالية

هذه النسخة مرتبطة بالفعل بمشروع الفريق. لتشغيلها على جهاز آخر بنفس المشروع ابدأ بـ [دليل الإرسال والتشغيل](HANDOVER_AR.md). خطوات إنشاء وربط Firebase أدناه مرجع لمن يريد مشروعًا مستقلًا.

# تشغيل Smart Campus

## 1. تجربة سريعة من غير Firebase

افتح فولدر المشروع نفسه في VS Code، وافتح Terminal بداخله. لازم يكون فيه ملف `pubspec.yaml`.

```powershell
flutter pub get
flutter run -d chrome
```

اضغط **Open demo**. وضع التجربة هو الوضع الافتراضي. البروفايل فيه محلي والإعلانات أمثلة ثابتة، وليس بديلًا عن متطلبات Firebase. الجدول والثيم يعملان محليًا، والطقس يأتي من API حقيقي ويحتاج إنترنت. لا تدخل بيانات حساب حقيقي في وضع التجربة.

لو Chrome مش ظاهر، استخدم `flutter devices`. في VS Code تقدر تختار إعداد **Smart Campus - Demo** وتضغط F5 بعد تحديد الجهاز.

## 2. تشغيله على Android

الأدوات المطلوبة: Flutter SDK وAndroid Studio مع Android SDK، وإضافة Flutter في VS Code. افحصها:

```powershell
flutter doctor
```

على موبايل Android، فعّل Developer options ثم USB debugging، ووصل كابل البيانات ووافق على رسالة السماح من الموبايل. أو شغّل محاكي من Device Manager في Android Studio.

```powershell
flutter devices
flutter run -d DEVICE_ID
```

استبدل `DEVICE_ID` بالمعرّف الظاهر. التطبيق يستهدف Android 7 أو أحدث. لو إعداد Android ناقص، اتبع ملاحظات `flutter doctor`؛ لا تحتاج Windows desktop build.

## 3. ربط Firebase الحقيقي

1. افتح [Firebase Console](https://console.firebase.google.com/) بحسابك، وأنشئ مشروعًا. Google Analytics ليس مطلوبًا لهذا التطبيق.
2. من Authentication > Sign-in method فعّل Email/Password.
3. أنشئ Cloud Firestore في Native mode واختر منطقة مناسبة. من تبويب Rules انسخ محتوى `firebase/firestore.rules` واضغط Publish.
4. أنشئ Realtime Database **قبل** تشغيل FlutterFire، ثم انسخ `firebase/database.rules.json` إلى تبويب Rules واضغط Publish.
5. للإعلانات: من Data أنشئ عقدة اسمها `announcements`، واضغط عليها ثم Import JSON، واستورد `firebase/sample_announcements.json` **داخل هذه العقدة**. لا تستورده في الجذر حتى لا تكتب فوق بيانات أخرى.
6. لا تحتاج Firebase Storage. الصور روابط HTTPS فقط.

ثبّت Firebase CLI حسب [الدليل الرسمي](https://firebase.google.com/docs/cli). لو Node.js مثبت، يمكنك استخدام:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

من فولدر المشروع شغّل:

```powershell
dart pub global run flutterfire_cli:flutterfire configure
```

اختر مشروع Firebase الخاص بك ثم Android وWeb. اسم حزمة Android هو `com.student.smart_campus`. وافق على استبدال `lib/firebase_options.dart`: ملف الإعداد الحالي مولد لمشروع الفريق؛ هذه الخطوة مطلوبة عند ربط نسخة جديدة بمشروع Firebase مختلف. اترك ملفات الإعداد التي ينتجها FlutterFire في أماكنها، ولا تنسخ ملف service account إلى المشروع.

أوقف النسخة القديمة تمامًا ثم شغّل الوضع الحقيقي:

```powershell
flutter run -d chrome --dart-define=DEMO_MODE=false
```

أو على الموبايل:

```powershell
flutter run -d DEVICE_ID --dart-define=DEMO_MODE=false
```

في VS Code اختر **Smart Campus - Firebase**. وضع التجربة لا يتحول تلقائيًا للوضع الحقيقي بمجرد إضافة الإعدادات؛ لازم تختار التشغيل الحقيقي.

## 4. التأكد من الربط

- أنشئ حسابًا جديدًا. افتح Firestore وتأكد من وجود `users/{uid}` بالحقول `name`, `email`, `photoUrl`, `createdAt`.
- اقفل التطبيق وافتحه بنفس وضع التشغيل: الحساب يظل مسجلًا.
- عدّل الاسم والصورة من Profile. جرّب رابط HTTPS غير صالح لرؤية الأحرف البديلة، أو اترك الرابط فارغًا.
- افتح Announcements، ثم غيّر عنوان إعلان من Firebase Console. لازم يتحدث بدون Refresh. جرّب الإضافة والحذف أيضًا. `timestamp` رقم بالمللي ثانية، وليس نصًا؛ مثال `1790841600000`.
- لو الإعلانات لا تعمل، راجع `databaseURL` في ملف Firebase الناتج. لو قاعدة البيانات اتعملت بعد الربط، أعد تشغيل FlutterFire. يمكن تحديد الرابط صراحةً بالاختيار الموضح أدناه.

```powershell
flutter run -d chrome --dart-define=DEMO_MODE=false --dart-define=FIREBASE_DATABASE_URL=https://YOUR-DATABASE-URL
```

استبدل الرابط بالرابط الكامل من Realtime Database Console. القواعد تسمح للمستخدم المسجل بقراءة الإعلانات، والإضافة والتعديل والحذف من Console فقط. تعديل القواعد إلى قراءة وكتابة عامة غير مطلوب.

## 5. اختبار الأوفلاين والثيم

سجّل الدخول أولًا ثم أضف محاضرة. فعّل وضع الطيران على موبايل Android، وجرب إضافة وتعديل وحذف محاضرة. اقفل التطبيق وافتحه وأنت أوفلاين: بيانات الجدول محفوظة على نفس الجهاز. إعلانات Firebase والطقس ليست جزءًا من ضمان العمل أوفلاين. الثيم محفوظ حتى بعد إعادة التشغيل.

جدول كل حساب منفصل باستخدام `schedule_UID` داخل Hive. تسجيل الخروج لا يحذف الجدول. حذف بيانات التطبيق أو إلغاء تثبيته يحذف التخزين المحلي. لا يوجد تزامن للجدول بين الأجهزة.

تشغيل Web مفيد للتجربة، لكن مناقشة وضع الطيران يفضل تنفيذها على Android. المتصفح يحتاج تحميل التطبيق أولًا؛ لم ننفذ تحميلًا أوليًا كاملًا للويب بدون إنترنت.

## 6. تغيير مكان الطقس

عدّل `location`, `latitude`, `longitude` في `lib/services/weather_service.dart` لموقع جامعتك. القيم الحالية للإسكندرية، وليست تحديدًا تلقائيًا لموقع الجامعة. لا نطلب GPS أو API key. البيانات من [Open-Meteo](https://open-meteo.com/en/docs).

## 7. التحقق وبناء APK

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

ده APK لوضع التجربة. لبناء APK الحقيقي بعد إعداد Firebase:

```powershell
flutter build apk --debug --dart-define=DEMO_MODE=false
```

المسار الناتج `build/app/outputs/flutter-apk/app-debug.apk`. ده بناء للمشروع الدراسي، وليس إعداد نشر متجر.

## 8. مشاكل شائعة

| المشكلة | الحل |
| --- | --- |
| Setup needed | شغّل الوضع التجريبي أو نفّذ FlutterFire ثم أوقف التطبيق وشغله من جديد |
| Access denied | انشر القواعد في **كل قاعدة على حدة** وتأكد من تسجيل الدخول |
| Profile is not available yet | اضغط Retry، وتأكد من وجود مستند المستخدم في Firestore |
| الإعلانات لا تظهر | راجع عقدة announcements وdatabaseURL وصلاحيات القراءة |
| API لا يعمل | جرّب الإنترنت ثم Retry؛ رسالة خطأ واضحة متوقعة عند انقطاعه |
| الصورة لا تظهر | استخدم رابطًا مباشرًا لصورة HTTPS؛ بعض المواقع تمنع عرض الصور خارجيًا |
| اختلاف نسخة SDK | استخدم Flutter 3.47.9 / Dart 3.13.7 أو إصدارًا متوافقًا أحدث؛ احتفظ بـpubspec.lock |
| NDK غير موجود أثناء بناء Android | من Android Studio > SDK Manager > SDK Tools فعّل Show Package Details وثبّت NDK 28.2.13676358؛ تم تثبيته في الجهاز الذي بُني عليه المشروع |
| أمر firebase غير معروف | ثبت Firebase CLI ثم أغلق وافتح Terminal |

لو هترفع على GitHub: ارفع السورس و`pubspec.lock` والتقرير والصور، واستبعد `build` و`.dart_tool` و`android/local.properties`. لا ترفع كلمات مرور أو service account keys. لا تحتاج نسخ قواعدك إلى test mode.
