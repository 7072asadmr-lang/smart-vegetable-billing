import 'package:flutter_test/flutter_test.dart';
import 'package:smart_vegetable_billing/models/invoice.dart';
import 'package:smart_vegetable_billing/models/invoice_item.dart';

void main() {
  test('calculates weighted invoice totals with item and flat discounts', () {
    final invoice = Invoice(
      invoiceNumber: 'SVB-000001',
      createdAt: DateTime(2026, 7, 13, 10),
      flatDiscount: 20,
      items: const [
        InvoiceItem(productId: 1, productName: 'Potato', categoryName: 'Vegetables', quantity: 500, unit: 'gram', rate: 120, discount: 10),
        InvoiceItem(productId: 2, productName: 'Apple', categoryName: 'Fruits', quantity: 1250, unit: 'gram', rate: 400, discount: 0),
      ],
    );

    expect(invoice.subtotal, 560);
    expect(invoice.itemDiscountTotal, 10);
    expect(invoice.totalBeforeFlatDiscount, 550);
    expect(invoice.grandTotal, 530);
  });

  test('item discount never creates negative net amount', () {
    const item = InvoiceItem(productId: 1, productName: 'Tomato', categoryName: 'Vegetables', quantity: 250, unit: 'gram', rate: 200, discount: 100);
    expect(item.grossAmount, 50);
    expect(item.netAmount, 0);
  });
}
