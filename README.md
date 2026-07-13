# Smart Vegetable Billing

Production-ready offline Flutter billing app for vegetable, fruit, and daily grocery shops.

## Features

- Offline billing with local SQLite database
- Product, category, customer, invoice, settings, reports, backup and restore modules
- Elderly-friendly Material 3 UI with large buttons and readable text
- Gram-based billing with pao, kg, piece, bundle, box, tray and crate support
- Item discount and flat invoice discount with validation
- PDF invoice generation, WhatsApp sharing, CSV export and print support
- Invoice history search, filters, duplication and re-sharing
- Daily, weekly, monthly, yearly and custom date reports
- Light, dark and system themes
- English/Urdu localization-ready structure

## Free Build Guide

1. Install Flutter SDK from https://flutter.dev.
2. Install Android Studio and Android SDK Platform 35 or newer.
3. Open this folder in Android Studio or VS Code.
4. Run `flutter pub get`.
5. Start an Android emulator or connect an Android phone with USB debugging enabled.
6. Run `flutter run`.
7. Build debug APK with `flutter build apk --debug`.
8. Build release APK with `flutter build apk --release`.
9. Output APK: `build/app/outputs/flutter-apk/app-release.apk`.
10. For a signed APK, create a keystore, configure `android/key.properties`, then run `flutter build apk --release`.

## Change App Name

- Edit `android/app/src/main/AndroidManifest.xml`
- Change `android:label`
- Edit `ios/Runner/Info.plist` if iOS is needed later

## Change Package Name

- Android package is `com.smartbilling.vegetable`
- Update `android/app/build.gradle.kts`, `AndroidManifest.xml`, and Kotlin package folders.

## Change Version

- Edit `version` in `pubspec.yaml`.

## Maintenance

- Keep packages updated with `flutter pub outdated`.
- Backup database before major updates.
- Run `flutter test` before release.
- Run `flutter analyze` before release.

## Troubleshooting

- `flutter not found`: Add Flutter `bin` folder to PATH.
- Android license errors: Run `flutter doctor --android-licenses`.
- Gradle errors: Open Android Studio once and let it install the recommended SDK tools.
- Phone install blocked: Enable "Install unknown apps" for the file manager.
