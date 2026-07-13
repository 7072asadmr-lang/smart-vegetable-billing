import '../database/app_database.dart';
import '../models/customer.dart';

class CustomerRepository {
  CustomerRepository(this._database);
  final AppDatabase _database;

  Future<List<Customer>> all({String query = ''}) async {
    final q = query.trim();
    final rows = await _database.db.query(
      'customers',
      where: q.isEmpty ? null : '(name LIKE ? OR phone LIKE ?)',
      whereArgs: q.isEmpty ? null : ['%$q%', '%$q%'],
      orderBy: 'last_purchase_at DESC, name ASC',
    );
    return rows.map(Customer.fromMap).toList();
  }

  Future<int?> findOrCreate(String name, String phone) async {
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty && cleanPhone.isEmpty) return null;
    if (cleanPhone.isNotEmpty) {
      final rows = await _database.db.query('customers', where: 'phone = ?', whereArgs: [cleanPhone], limit: 1);
      if (rows.isNotEmpty) return rows.first['id'] as int;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    return _database.db.insert('customers', {
      'name': cleanName,
      'phone': cleanPhone,
      'address': '',
      'notes': '',
      'total_spending': 0,
      'invoice_count': 0,
      'last_purchase_at': null,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> applyInvoice(int? id, double amount, DateTime date) async {
    if (id == null) return;
    await _database.db.rawUpdate(
      'UPDATE customers SET total_spending = total_spending + ?, invoice_count = invoice_count + 1, last_purchase_at = ?, updated_at = ? WHERE id = ?',
      [amount, date.millisecondsSinceEpoch, DateTime.now().millisecondsSinceEpoch, id],
    );
  }
}
