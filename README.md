# Sikka Streak

A savings challenge tracker. It never collects or moves money.
Needs a recent stable Flutter (Dart 3.5+).

```bash
cd sikka_streak
flutter create . --platforms=android --org com.aos   # adds the android/ folder
flutter pub get
flutter test
flutter run
flutter build apk --release
```

Data stays on the phone. Daily reminders are not in this version.
