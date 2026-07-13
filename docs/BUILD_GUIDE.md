# Build Guide

## Install Free Tools

1. Download Flutter SDK from https://flutter.dev.
2. Extract Flutter to a simple path such as `C:\src\flutter`.
3. Add `C:\src\flutter\bin` to PATH.
4. Install Android Studio.
5. Install Android SDK Platform 35 or newer, Android SDK Build-Tools and Platform-Tools.
6. Run `flutter doctor`.
7. Accept Android licenses with `flutter doctor --android-licenses`.

## Run App

```bash
flutter pub get
flutter run
```

## Build APK

```bash
flutter build apk --debug
flutter build apk --release
```

Release APK location:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Signed Release APK

1. Create keystore with Java keytool.
2. Add `android/key.properties`.
3. Replace the debug signing config in `android/app/build.gradle.kts`.
4. Run `flutter build apk --release`.

## Update App

1. Increase `version` in `pubspec.yaml`.
2. Keep the same package name.
3. Build the release APK.
4. Install the new APK on the phone.

## Customize

- App name: `android/app/src/main/AndroidManifest.xml`
- Package name: `android/app/build.gradle.kts`
- Version: `pubspec.yaml`
- App icon: replace Android launcher icons with Android Studio Image Asset
