# Study Quest — لعبة المذاكرة 🎮📚

حوّل المذاكرة إلى مغامرة RPG: أنشئ مهامك، أنجز جلسات التركيز، اجمع الخبرة والعملات، وافتح المكافآت.

## المميزات
- واجهة عربية RTL بتصميم داكن Material 3.
- لوحة لاعب للمستوى والخبرة والعملات وسلسلة الالتزام.
- مهام بمواد وأولويات ومدد زمنية قابلة للتخصيص.
- مؤقت Pomodoro (5/25/50 دقيقة) مع إيقاف واستكمال وإعادة ضبط.
- مكافآت XP وعملات عند إنهاء المهام وجلسات التركيز.
- متجر عناصر تجميلية وإنجازات قابلة للفتح.
- إحصائيات أسبوعية ووقت تركيز محفوظ.
- حفظ محلي دون إنترنت باستخدام SharedPreferences.

## المتطلبات
Flutter 3.24+ و Dart 3.5+.

## التشغيل على Android
من داخل مجلد المستودع نفّذ الأوامر التالية على macOS / Linux:

```bash
flutter create --platforms=android --project-name study_quest study_quest_android
cp pubspec.yaml study_quest_android/pubspec.yaml
rm -rf study_quest_android/lib
cp -R lib study_quest_android/lib
cd study_quest_android
flutter pub get
flutter run
```

على Windows: أنشئ مشروع Android بالأمر الأول، ثم انسخ `pubspec.yaml` ومجلد `lib` إلى مجلد المشروع الجديد واستبدل الملفات الموجودة، وبعدها شغّل `flutter pub get` و `flutter run`.

## إنشاء APK
داخل مجلد `study_quest_android`:
```bash
flutter build apk --release
```
المسار المتوقع: `build/app/outputs/flutter-apk/app-release.apk`.

## بناء APK من GitHub
يوجد Workflow باسم **Build Android APK** يدعم التشغيل اليدوي من تبويب **Actions**. بعد نجاحه، نزّل Artifact باسم `study-quest-android-apk`.

المستودع يحتوي على كود المصدر؛ لم يتم رفع APK جاهز مسبقًا.
