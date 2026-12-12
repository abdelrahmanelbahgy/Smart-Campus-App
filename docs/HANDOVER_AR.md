# إرسال المشروع وتشغيله على جهاز آخر

## تبعت إيه؟

ابعت ملف **Smart_Campus_Source.zip المحدث**. تقدر ترفعه على Google Drive أو تبعته كملف/مستند على وسيلة التواصل التي تختارها. المستلم ينزله، يعمل **Extract All**، ويفتح فولدر `smart_campus` الذي يحتوي `pubspec.yaml` في VS Code. لا يشغل المشروع من داخل ZIP.

الحزمة فيها كود `lib`، ومنصتا `android` و`web`، و`pubspec.yaml` و`pubspec.lock`، والاختبارات، وقواعد Firebase، وإعدادات الربط الحالية، ودليلا الفريق الجديدان في `docs/TEAM_GUIDE_AR.pdf` و`docs/TEAM_GUIDE_EN.pdf`.

## المستلم يشغل نفس Firebase بتاع الفريق

1. يثبت Flutter وVS Code وChrome. المشروع طُوّر باستخدام Flutter 3.47.9 / Dart 3.13.7؛ يستخدم نسخة متوافقة مع قيد SDK في `pubspec.yaml`.
2. يفتح الفولدر المفكوك في VS Code، ويثبت إضافتي Flutter وDart المقترحتين إذا احتاجهما للشرح والتطوير.
3. من Terminal داخل الفولدر:

```powershell
flutter --version
flutter pub get
flutter run -d chrome --dart-define=DEMO_MODE=false
```

على Windows يمكنه أيضًا تشغيل `RUN_FIREBASE.bat` بعد تجهيز Flutter وPATH.

**لا يحتاج Firebase CLI أو npm أو FlutterFire أو تسجيل الدخول بحساب Google الخاص بك لمجرد تشغيل النسخة المرتبطة.** هذه الأدوات مطلوبة لإعادة إعداد الربط أو إدارة المشروع. ينشئ حسابه التجريبي من التطبيق، أو يستخدم حساب اختبار مخصصًا باتفاق الفريق.

الإعلانات تأتي من نفس مشروع Firebase. لكل حساب بروفايله. الجدول محفوظ محليًا على جهاز المستلم؛ إرسال الكود لا ينسخ جدول جهازك أو جلسة دخولك إليه. كذلك الثيم المحلي قد يبدأ بالقيمة الافتراضية على الجهاز الجديد.

## ملفات الربط التي يجب تضمينها

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

هذه إعدادات عميل Firebase، وليست كلمة مرور حساب الإدارة. مفاتيح Firebase العميلة تعرف المشروع؛ قواعد الوصول هي التي تتحكم في البيانات. [توضيح Firebase الرسمي](https://firebase.google.com/docs/projects/api-keys).

لا ترسل باسورد حسابك، أو جلسة Firebase CLI من جهازك، أو private key لـservice account، أو مفاتيح توقيع خاصة. الحزمة لا تتضمن هذه العناصر.

## ملفات لا نرسلها

`build/`, `.dart_tool/`, `.gradle/`, `.idea/`, `android/local.properties` وملفات logs. تتولد الملفات المطلوبة من جديد على جهاز المستلم. تم استبعادها من الحزمة المحدثة.

## لو يريد نسخة Demo فقط

```powershell
flutter run -d chrome --dart-define=DEMO_MODE=true
```

يضغط Open demo. هذا مناسب لفهم الواجهات، لكنه لا يثبت متطلبات الحسابات والإعلانات السحابية.

## لو يريد مشروع Firebase مستقلًا

ينشئ مشروعه، ويفعل Email/Password، وينشئ Firestore وRealtime Database وينشر القواعد المرفقة. بعد تثبيت Node.js/Firebase CLI وFlutterFire يسجل الدخول **بحسابه هو** ثم ينفذ من فولدر المشروع، في سطر واحد:

```powershell
dart pub global run flutterfire_cli:flutterfire configure --project=YOUR_PROJECT_ID --platforms=android,web
```

يستبدل `YOUR_PROJECT_ID` بمعرف مشروعه. يوافق على استبدال إعدادات النسخة **داخل نسخته هو**. الحزمة لا تنسخ حسابات أو بيانات Firebase إلى مشروع آخر؛ يبدأ ببيانات اختباره.

## لو يريد تطبيقًا يثبته فقط على Android

APK وحده للتثبيت والتجربة، وليس لقراءة السورس في VS Code. لبناء نسخة حقيقية من الكود الحالي بعد تجهيز Android SDK:

```powershell
flutter build apk --debug --dart-define=DEMO_MODE=false
```

الملف الناتج: `build/app/outputs/flutter-apk/app-debug.apk`. آخر APK قديم أُنتج قبل تعديلات السبت والإسكندرية وإصلاح التحميل كان **Demo**؛ لا ترسله على أنه نسخة حقيقية محدثة. لم نبن أو نختبر APK جديدًا ضمن إعادة كتابة التقرير.

## مراجعة سريعة لو ظهر خطأ

| الرسالة | ما يراجعه المستلم |
| --- | --- |
| flutter غير معروف | تثبيت Flutter وإضافته إلى PATH ثم فتح Terminal جديد |
| SDK غير متوافق | `flutter --version` وقيد `environment.sdk` في pubspec |
| Packages ناقصة | `flutter pub get` من الفولدر الذي يحتوي pubspec.yaml |
| Setup needed | ملف firebase_options والمنصة المطلوبة ووضع التشغيل |
| Permission denied | الحساب وقواعد القاعدة المنشورة؛ لا يفتح القراءة/الكتابة للعامة |

## حالة النسخة المرسلة

مصدر Firebase مربوط. المستخدم اختبر على Web الحسابات والبروفايل والصورة والثيم والجدول الأوفلاين وفصل الجداول والإعلانات اللحظية والطقس وحالات الخطأ والتحميل. اختبارات Android بعد إغلاق التطبيق ووضع الطيران وتكبير خط الجهاز ما زالت مرحلة قادمة.
