import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/product.dart';

class ProductRepository {
  ProductRepository(this._database);
  final AppDatabase _database;

  Future<List<Product>> all({String query = '', int? categoryId, bool archived = false}) async {
    final where = <String>['is_archived = ?'];
    final args = <Object?>[archived ? 1 : 0];
    if (categoryId != null) {
      where.add('category_id = ?');
      args.add(categoryId);
    }
    if (query.trim().isNotEmpty) {
      where.add('(name LIKE ? OR search_keywords LIKE ?)');
      args
        ..add('%${query.trim()}%')
        ..add('%${query.trim()}%');
    }
    final rows = await _database.db.query(
      'products',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'is_favorite DESC, display_order ASC, name ASC',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> byId(int id) async {
    final rows = await _database.db.query('products', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  Future<int> save(Product product) async {
    if (product.pricePerKg < 0 || (product.pricePerPiece ?? 0) < 0) {
      throw ArgumentError('Price cannot be negative');
    }
    if (product.id == null) {
      return _database.db.insert('products', product.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
    }
    await _database.db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
    return product.id!;
  }

  Future<void> setFavorite(int id, bool favorite) => _database.db.update('products', {'is_favorite': favorite ? 1 : 0, 'updated_at': DateTime.now().millisecondsSinceEpoch}, where: 'id = ?', whereArgs: [id]);
  Future<void> archive(int id, bool archived) => _database.db.update('products', {'is_archived': archived ? 1 : 0, 'updated_at': DateTime.now().millisecondsSinceEpoch}, where: 'id = ?', whereArgs: [id]);
}
