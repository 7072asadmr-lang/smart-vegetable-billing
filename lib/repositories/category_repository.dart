import '../database/app_database.dart';
import '../models/category.dart';
import 'package:sqflite/sqflite.dart';

class CategoryRepository {
  CategoryRepository(this._database);
  final AppDatabase _database;

  Future<List<ProductCategory>> all({bool includeInactive = false}) async {
    final rows = await _database.db.query(
      'categories',
      where: includeInactive ? null : 'is_active = 1',
      orderBy: 'display_order ASC, name ASC',
    );
    return rows.map(ProductCategory.fromMap).toList();
  }

  Future<int> save(ProductCategory category) async {
    if (category.id == null) {
      return _database.db.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
    }
    await _database.db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
    return category.id!;
  }

  Future<void> archive(int id) => _database.db.update('categories', {'is_active': 0, 'updated_at': DateTime.now().millisecondsSinceEpoch}, where: 'id = ?', whereArgs: [id]);
}

