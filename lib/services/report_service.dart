import 'package:collection/collection.dart';

import '../models/invoice.dart';
import '../models/report_summary.dart';

class ReportService {
  const ReportService();

  ReportSummary summarize(List<Invoice> invoices) {
    if (invoices.isEmpty) {
      return const ReportSummary(totalSales: 0, totalDiscount: 0, invoiceCount: 0, averageInvoice: 0, highestInvoice: 0, lowestInvoice: 0, topProduct: '-', bestCustomer: '-');
    }
    final sales = invoices.fold<double>(0, (sum, invoice) => sum + invoice.grandTotal);
    final discount = invoices.fold<double>(0, (sum, invoice) => sum + invoice.itemDiscountTotal + invoice.flatDiscount);
    final productTotals = <String, double>{};
    final customerTotals = <String, double>{};
    for (final invoice in invoices) {
      final customer = invoice.customerName.trim().isEmpty ? 'Walk-in Customer' : invoice.customerName.trim();
      customerTotals[customer] = (customerTotals[customer] ?? 0) + invoice.grandTotal;
      for (final item in invoice.items) {
        productTotals[item.productName] = (productTotals[item.productName] ?? 0) + item.netAmount;
      }
    }
    final sortedAmounts = invoices.map((e) => e.grandTotal).sorted();
    return ReportSummary(
      totalSales: sales,
      totalDiscount: discount,
      invoiceCount: invoices.length,
      averageInvoice: sales / invoices.length,
      highestInvoice: sortedAmounts.last,
      lowestInvoice: sortedAmounts.first,
      topProduct: _maxKey(productTotals),
      bestCustomer: _maxKey(customerTotals),
    );
  }

  String _maxKey(Map<String, double> values) {
    if (values.isEmpty) return '-';
    return values.entries.sorted((a, b) => b.value.compareTo(a.value)).first.key;
  }
}
