import '../core/utils/money.dart';

class InvoiceItem {
  const InvoiceItem({
    this.id,
    this.invoiceId,
    required this.productId,
    required this.productName,
    required this.categoryName,
    required this.quantity,
    required this.unit,
    required this.rate,
    this.discount = 0,
  });

  final int? id;
  final int? invoiceId;
  final int productId;
  final String productName;
  final String categoryName;
  final int quantity;
  final String unit;
  final double rate;
  final double discount;

  double get grossAmount => unit == 'gram' || unit == 'kg' ? Money.clean(quantity * rate / 1000) : Money.clean(quantity * rate);
  double get netAmount => Money.clean((grossAmount - discount).clamp(0, grossAmount));

  InvoiceItem copyWith({int? id, int? invoiceId, int? quantity, String? unit, double? rate, double? discount}) {
    return InvoiceItem(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      productId: productId,
      productName: productName,
      categoryName: categoryName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      rate: rate ?? this.rate,
      discount: discount ?? this.discount,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'invoice_id': invoiceId,
        'product_id': productId,
        'product_name': productName,
        'category_name': categoryName,
        'quantity': quantity,
        'unit': unit,
        'rate': rate,
        'gross_amount': grossAmount,
        'discount': discount,
        'net_amount': netAmount,
      };

  factory InvoiceItem.fromMap(Map<String, Object?> map) => InvoiceItem(
        id: map['id'] as int?,
        invoiceId: map['invoice_id'] as int?,
        productId: map['product_id'] as int,
        productName: map['product_name'] as String,
        categoryName: map['category_name'] as String? ?? '',
        quantity: map['quantity'] as int,
        unit: map['unit'] as String? ?? 'gram',
        rate: (map['rate'] as num).toDouble(),
        discount: (map['discount'] as num? ?? 0).toDouble(),
      );
}
