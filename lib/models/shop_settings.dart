import '../config/app_config.dart';

class ShopSettings {
  const ShopSettings({
    this.shopName = AppConfig.appName,
    this.ownerName = '',
    this.phone = '',
    this.whatsapp = '',
    this.address = '',
    this.currency = AppConfig.currency,
    this.invoicePrefix = AppConfig.defaultInvoicePrefix,
    this.nextInvoiceNumber = 1,
    this.themeMode = 'system',
    this.languageCode = 'en',
    this.footerMessage = 'Fresh products, fair prices.',
    this.thankYouMessage = 'Thank you for shopping with us!',
    this.confirmBeforeDelete = true,
  });

  final String shopName;
  final String ownerName;
  final String phone;
  final String whatsapp;
  final String address;
  final String currency;
  final String invoicePrefix;
  final int nextInvoiceNumber;
  final String themeMode;
  final String languageCode;
  final String footerMessage;
  final String thankYouMessage;
  final bool confirmBeforeDelete;

  ShopSettings copyWith({
    String? shopName,
    String? ownerName,
    String? phone,
    String? whatsapp,
    String? address,
    String? currency,
    String? invoicePrefix,
    int? nextInvoiceNumber,
    String? themeMode,
    String? languageCode,
    String? footerMessage,
    String? thankYouMessage,
    bool? confirmBeforeDelete,
  }) {
    return ShopSettings(
      shopName: shopName ?? this.shopName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      address: address ?? this.address,
      currency: currency ?? this.currency,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      nextInvoiceNumber: nextInvoiceNumber ?? this.nextInvoiceNumber,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      footerMessage: footerMessage ?? this.footerMessage,
      thankYouMessage: thankYouMessage ?? this.thankYouMessage,
      confirmBeforeDelete: confirmBeforeDelete ?? this.confirmBeforeDelete,
    );
  }

  Map<String, Object?> toMap() => {
        'id': 1,
        'shop_name': shopName,
        'owner_name': ownerName,
        'phone': phone,
        'whatsapp': whatsapp,
        'address': address,
        'currency': currency,
        'invoice_prefix': invoicePrefix,
        'next_invoice_number': nextInvoiceNumber,
        'theme_mode': themeMode,
        'language_code': languageCode,
        'footer_message': footerMessage,
        'thank_you_message': thankYouMessage,
        'confirm_before_delete': confirmBeforeDelete ? 1 : 0,
      };

  factory ShopSettings.fromMap(Map<String, Object?> map) => ShopSettings(
        shopName: map['shop_name'] as String? ?? AppConfig.appName,
        ownerName: map['owner_name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        whatsapp: map['whatsapp'] as String? ?? '',
        address: map['address'] as String? ?? '',
        currency: map['currency'] as String? ?? AppConfig.currency,
        invoicePrefix: map['invoice_prefix'] as String? ?? AppConfig.defaultInvoicePrefix,
        nextInvoiceNumber: map['next_invoice_number'] as int? ?? 1,
        themeMode: map['theme_mode'] as String? ?? 'system',
        languageCode: map['language_code'] as String? ?? 'en',
        footerMessage: map['footer_message'] as String? ?? '',
        thankYouMessage: map['thank_you_message'] as String? ?? 'Thank you for shopping with us!',
        confirmBeforeDelete: (map['confirm_before_delete'] as int? ?? 1) == 1,
      );
}
