import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/utils/money.dart';
import '../core/utils/weight.dart';
import '../models/invoice.dart';
import '../models/shop_settings.dart';

class PdfInvoiceService {
  Future<File> generate(Invoice invoice, ShopSettings settings) async {
    final doc = pw.Document();
    final date = DateFormat('dd MMM yyyy').format(invoice.createdAt);
    final time = DateFormat('hh:mm a').format(invoice.createdAt);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                  pw.Text(settings.shopName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.Text(settings.address),
                  pw.Text('Phone: ${settings.phone}'),
                ]),
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                  pw.Text('Invoice', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.Text(invoice.invoiceNumber),
                  pw.Text('$date  $time'),
                ]),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Text('Customer: ${invoice.customerName.isEmpty ? 'Walk-in Customer' : invoice.customerName}'),
            if (invoice.customerPhone.isNotEmpty) pw.Text('Mobile: ${invoice.customerPhone}'),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: ['Product', 'Weight/Qty', 'Rate', 'Amount', 'Discount', 'Total'],
              data: invoice.items
                  .map((item) => [
                        item.productName,
                        WeightText.format(item.quantity, unit: item.unit),
                        Money.format(item.rate),
                        Money.format(item.grossAmount),
                        Money.format(item.discount),
                        Money.format(item.netAmount),
                      ])
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.green800),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            pw.SizedBox(height: 20),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Container(
                width: 220,
                child: pw.Column(children: [
                  _row('Subtotal', Money.format(invoice.subtotal)),
                  _row('Item Discount', Money.format(invoice.itemDiscountTotal)),
                  _row('Flat Discount', Money.format(invoice.flatDiscount)),
                  pw.Divider(),
                  _row('Grand Total', Money.format(invoice.grandTotal), bold: true),
                ]),
              ),
            ),
            pw.Spacer(),
            pw.Center(child: pw.Text(settings.thankYouMessage, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
            if (settings.footerMessage.isNotEmpty) pw.Center(child: pw.Text(settings.footerMessage)),
          ],
        ),
      ),
    );
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'invoices'));
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final file = File(p.join(folder.path, '${invoice.invoiceNumber}.pdf'));
    await file.writeAsBytes(await doc.save(), flush: true);
    return file;
  }

  Future<void> printInvoice(Invoice invoice, ShopSettings settings) async {
    final file = await generate(invoice, settings);
    await Printing.layoutPdf(onLayout: (_) => file.readAsBytes());
  }

  pw.Widget _row(String label, String value, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
            pw.Text(value, style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          ],
        ),
      );
}
