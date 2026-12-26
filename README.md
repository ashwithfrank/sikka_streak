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

## Release
1. `keytool -genkey -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Move `upload.jks` to `android/app/` and create `android/key.properties`:
```
storeFile=upload.jks
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
```
3. `flutter build appbundle --release`

Back up the keystore and never commit it. Without key.properties the build is debug-signed.
