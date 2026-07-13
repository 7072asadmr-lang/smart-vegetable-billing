# Maintenance Guide

## Package List

- `provider`: state management
- `sqflite`: local database
- `path_provider` and `path`: local files
- `intl`: dates and currency
- `pdf` and `printing`: invoice PDF and print flow
- `share_plus` and `url_launcher`: WhatsApp and normal sharing
- `file_picker`: restore file selection
- `csv`: Excel-ready export
- `fl_chart`: reports chart
- `open_filex`: opening generated PDFs

## Release Checklist

1. Run `flutter pub get`.
2. Run `flutter analyze`.
3. Run `flutter test`.
4. Create a manual invoice on a real Android phone.
5. Verify WhatsApp share, PDF generation, PDF open and print.
6. Create a backup and confirm file size is greater than zero.
7. Install release APK on Android 10+ and Android 14+ devices when available.

## Future Expansion

Architecture is ready for barcode scanning, voice input, thermal printer integration, inventory adjustments, waste entry, low stock alerts and cloud sync if the shop later asks for them.
