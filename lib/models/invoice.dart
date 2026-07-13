import '../core/utils/money.dart';
import 'invoice_item.dart';

class Invoice {
  const Invoice({
    this.id,
    required this.invoiceNumber,
    this.customerId,
    this.customerName = '',
    this.customerPhone = '',
    required this.createdAt,
    required this.items,
    this.flatDiscount = 0,
    this.note = '',
  });

  final int? id;
  final String invoiceNumber;
  final int? customerId;
  final String customerName;
  final String customerPhone;
  final DateTime createdAt;
  final List<InvoiceItem> items;
  final double flatDiscount;
  final String note;

  double get subtotal => Money.clean(items.fold<double>(0, (sum, item) => sum + item.grossAmount));
  double get itemDiscountTotal => Money.clean(items.fold<double>(0, (sum, item) => sum + item.discount));
  double get totalBeforeFlatDiscount => Money.clean(subtotal - itemDiscountTotal);
  double get grandTotal => Money.clean((totalBeforeFlatDiscount - flatDiscount).clamp(0, totalBeforeFlatDiscount));
  int get itemCount => items.length;

  Invoice copyWith({
    int? id,
    String? invoiceNumber,
    int? customerId,
    String? customerName,
    String? customerPhone,
    DateTime? createdAt,
    List<InvoiceItem>? items,
    double? flatDiscount,
    String? note,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      flatDiscount: flatDiscount ?? this.flatDiscount,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'invoice_number': invoiceNumber,
        'customer_id': customerId,
        'customer_name': customerName.trim(),
        'customer_phone': customerPhone.trim(),
        'created_at': createdAt.millisecondsSinceEpoch,
        'subtotal': subtotal,
        'item_discount_total': itemDiscountTotal,
        'flat_discount': flatDiscount,
        'grand_total': grandTotal,
        'item_count': itemCount,
        'note': note.trim(),
      };

  factory Invoice.fromMap(Map<String, Object?> map, List<InvoiceItem> items) => Invoice(
        id: map['id'] as int?,
        invoiceNumber: map['invoice_number'] as String,
        customerId: map['customer_id'] as int?,
        customerName: map['customer_name'] as String? ?? '',
        customerPhone: map['customer_phone'] as String? ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        items: items,
        flatDiscount: (map['flat_discount'] as num? ?? 0).toDouble(),
        note: map['note'] as String? ?? '',
      );
}
