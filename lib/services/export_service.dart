import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/invoice.dart';

class ExportService {
  Future<File> invoicesCsv(List<Invoice> invoices) async {
    final rows = [
      ['Invoice', 'Date', 'Customer', 'Phone', 'Subtotal', 'Discount', 'Grand Total'],
      for (final invoice in invoices)
        [
          invoice.invoiceNumber,
          invoice.createdAt.toIso8601String(),
          invoice.customerName,
          invoice.customerPhone,
          invoice.subtotal,
          invoice.itemDiscountTotal + invoice.flatDiscount,
          invoice.grandTotal,
        ],
    ];
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'invoice_export_${DateTime.now().millisecondsSinceEpoch}.csv'));
    await file.writeAsString(const ListToCsvConverter().convert(rows), flush: true);
    return file;
  }
}
