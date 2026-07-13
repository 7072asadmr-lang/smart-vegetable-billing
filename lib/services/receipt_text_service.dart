import 'package:intl/intl.dart';

import '../core/utils/money.dart';
import '../core/utils/weight.dart';
import '../models/invoice.dart';
import '../models/shop_settings.dart';

class ReceiptTextService {
  const ReceiptTextService();

  String build(Invoice invoice, ShopSettings settings) {
    final date = DateFormat('dd MMM yyyy').format(invoice.createdAt);
    final time = DateFormat('hh:mm a').format(invoice.createdAt);
    final buffer = StringBuffer()
      ..writeln(settings.shopName)
      ..writeln(settings.address)
      ..writeln('Phone: ${settings.phone}')
      ..writeln('Invoice: ${invoice.invoiceNumber}')
      ..writeln('Date: $date  Time: $time');
    if (invoice.customerName.trim().isNotEmpty) buffer.writeln('Customer: ${invoice.customerName}');
    if (invoice.customerPhone.trim().isNotEmpty) buffer.writeln('Mobile: ${invoice.customerPhone}');
    buffer.writeln('------------------------------');
    for (final item in invoice.items) {
      buffer
        ..writeln(item.productName)
        ..writeln('${WeightText.format(item.quantity, unit: item.unit)} x ${Money.format(item.rate)} = ${Money.format(item.grossAmount)}');
      if (item.discount > 0) buffer.writeln('Item Discount: ${Money.format(item.discount)}');
    }
    buffer
      ..writeln('------------------------------')
      ..writeln('Subtotal: ${Money.format(invoice.subtotal)}')
      ..writeln('Item Discount: ${Money.format(invoice.itemDiscountTotal)}')
      ..writeln('Flat Discount: ${Money.format(invoice.flatDiscount)}')
      ..writeln('Grand Total: ${Money.format(invoice.grandTotal)}')
      ..writeln(settings.thankYouMessage);
    if (settings.whatsapp.isNotEmpty) buffer.writeln('WhatsApp: ${settings.whatsapp}');
    if (settings.footerMessage.isNotEmpty) buffer.writeln(settings.footerMessage);
    return buffer.toString();
  }
}
