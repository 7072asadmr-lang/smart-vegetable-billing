import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/invoice.dart';
import '../models/invoice_item.dart';

class InvoiceRepository {
  InvoiceRepository(this._database);
  final AppDatabase _database;

  Future<Invoice> save(Invoice invoice) async {
    if (invoice.items.isEmpty) throw ArgumentError('Invoice must contain at least one product');
    if (invoice.flatDiscount > invoice.totalBeforeFlatDiscount) throw ArgumentError('Flat discount cannot exceed subtotal');
    return _database.db.transaction((txn) async {
      final invoiceId = await txn.insert('invoices', invoice.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
      final items = <InvoiceItem>[];
      for (final item in invoice.items) {
        if (item.discount > item.grossAmount) throw ArgumentError('Item discount cannot exceed item price');
        final itemWithInvoice = item.copyWith(invoiceId: invoiceId);
        final itemId = await txn.insert('invoice_items', itemWithInvoice.toMap());
        items.add(itemWithInvoice.copyWith(id: itemId));
      }
      return invoice.copyWith(id: invoiceId, items: items);
    });
  }

  Future<List<Invoice>> all({String query = '', bool newestFirst = true, DateTime? from, DateTime? to}) async {
    final where = <String>[];
    final args = <Object?>[];
    if (query.trim().isNotEmpty) {
      where.add('''
(invoice_number LIKE ? OR customer_name LIKE ? OR customer_phone LIKE ? OR id IN (
 SELECT invoice_id FROM invoice_items WHERE product_name LIKE ?
))''');
      args
        ..add('%${query.trim()}%')
        ..add('%${query.trim()}%')
        ..add('%${query.trim()}%')
        ..add('%${query.trim()}%');
    }
    if (from != null) {
      where.add('created_at >= ?');
      args.add(from.millisecondsSinceEpoch);
    }
    if (to != null) {
      where.add('created_at <= ?');
      args.add(to.millisecondsSinceEpoch);
    }
    final rows = await _database.db.query(
      'invoices',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: newestFirst ? 'created_at DESC' : 'created_at ASC',
    );
    final invoices = <Invoice>[];
    for (final row in rows) {
      invoices.add(await byId(row['id'] as int) ?? Invoice.fromMap(row, const []));
    }
    return invoices;
  }

  Future<Invoice?> byId(int id) async {
    final invoiceRows = await _database.db.query('invoices', where: 'id = ?', whereArgs: [id], limit: 1);
    if (invoiceRows.isEmpty) return null;
    final itemRows = await _database.db.query('invoice_items', where: 'invoice_id = ?', whereArgs: [id], orderBy: 'id ASC');
    return Invoice.fromMap(invoiceRows.first, itemRows.map(InvoiceItem.fromMap).toList());
  }

  Future<void> delete(int id) => _database.db.delete('invoices', where: 'id = ?', whereArgs: [id]);
}
