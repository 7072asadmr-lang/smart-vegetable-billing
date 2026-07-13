import '../database/app_database.dart';
import '../models/shop_settings.dart';

class SettingsRepository {
  SettingsRepository(this._database);
  final AppDatabase _database;

  Future<ShopSettings> load() async {
    final rows = await _database.db.query('settings', where: 'id = 1', limit: 1);
    return rows.isEmpty ? const ShopSettings() : ShopSettings.fromMap(rows.first);
  }

  Future<void> save(ShopSettings settings) async {
    await _database.db.insert('settings', settings.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String> reserveInvoiceNumber() async {
    return _database.db.transaction((txn) async {
      final row = (await txn.query('settings', where: 'id = 1', limit: 1)).first;
      final settings = ShopSettings.fromMap(row);
      final number = '${settings.invoicePrefix}-${settings.nextInvoiceNumber.toString().padLeft(6, '0')}';
      await txn.update('settings', {'next_invoice_number': settings.nextInvoiceNumber + 1}, where: 'id = 1');
      return number;
    });
  }
}
