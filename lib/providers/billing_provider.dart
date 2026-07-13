import 'package:flutter/material.dart';

import '../core/utils/money.dart';
import '../models/invoice.dart';
import '../models/invoice_item.dart';
import '../models/product.dart';
import '../repositories/repository_bundle.dart';
import '../services/invoice_calculator.dart';

class BillingProvider extends ChangeNotifier {
  BillingProvider(this._repositories);
  final RepositoryBundle _repositories;
  final InvoiceCalculator _calculator = const InvoiceCalculator();

  final customerName = TextEditingController();
  final customerPhone = TextEditingController();
  final invoiceNote = TextEditingController();
  final List<InvoiceItem> items = [];
  double flatDiscount = 0;
  bool saving = false;

  double get subtotal => Money.clean(items.fold<double>(0, (sum, item) => sum + item.grossAmount));
  double get itemDiscountTotal => Money.clean(items.fold<double>(0, (sum, item) => sum + item.discount));
  double get totalBeforeFlatDiscount => Money.clean(subtotal - itemDiscountTotal);
  double get grandTotal => Money.clean((totalBeforeFlatDiscount - flatDiscount).clamp(0, totalBeforeFlatDiscount));

  void addProduct(Product product, {int quantity = 1000, String unit = 'gram'}) {
    if (product.id == null) return;
    final index = items.indexWhere((item) => item.productId == product.id && item.unit == unit);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + quantity);
    } else {
      items.add(_calculator.itemFromProduct(product, quantity: quantity, unit: unit));
    }
    notifyListeners();
  }

  void updateQuantity(int productId, int quantity) {
    final index = items.indexWhere((item) => item.productId == productId);
    if (index < 0) return;
    items[index] = items[index].copyWith(quantity: quantity.clamp(1, 999999));
    notifyListeners();
  }

  void updateItemDiscount(int productId, double discount) {
    final index = items.indexWhere((item) => item.productId == productId);
    if (index < 0) return;
    items[index] = _calculator.applyItemDiscount(items[index], discount);
    notifyListeners();
  }

  void removeItem(int productId) {
    items.removeWhere((item) => item.productId == productId);
    flatDiscount = flatDiscount.clamp(0, totalBeforeFlatDiscount);
    notifyListeners();
  }

  void setFlatDiscount(double value) {
    flatDiscount = _calculator.applyFlatDiscount(totalBeforeFlatDiscount, value);
    notifyListeners();
  }

  Future<Invoice> createInvoice() async {
    if (items.isEmpty) throw StateError('Add at least one product');
    saving = true;
    notifyListeners();
    final customerId = await _repositories.customers.findOrCreate(customerName.text, customerPhone.text);
    final invoice = Invoice(
      invoiceNumber: await _repositories.settings.reserveInvoiceNumber(),
      customerId: customerId,
      customerName: customerName.text.trim(),
      customerPhone: customerPhone.text.trim(),
      createdAt: DateTime.now(),
      items: List.unmodifiable(items),
      flatDiscount: flatDiscount,
      note: invoiceNote.text.trim(),
    );
    final saved = await _repositories.invoices.save(invoice);
    await _repositories.customers.applyInvoice(customerId, saved.grandTotal, saved.createdAt);
    clear();
    saving = false;
    notifyListeners();
    return saved;
  }

  void clear() {
    customerName.clear();
    customerPhone.clear();
    invoiceNote.clear();
    items.clear();
    flatDiscount = 0;
  }
}
