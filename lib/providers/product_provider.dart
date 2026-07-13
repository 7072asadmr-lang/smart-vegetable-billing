import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../repositories/repository_bundle.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._repositories);
  final RepositoryBundle _repositories;

  List<ProductCategory> categories = [];
  List<Product> products = [];
  bool loading = true;
  String query = '';
  int? selectedCategoryId;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    categories = await _repositories.categories.all();
    products = await _repositories.products.all(query: query, categoryId: selectedCategoryId);
    loading = false;
    notifyListeners();
  }

  Future<void> search(String value) async {
    query = value;
    products = await _repositories.products.all(query: query, categoryId: selectedCategoryId);
    notifyListeners();
  }

  Future<void> filterCategory(int? id) async {
    selectedCategoryId = id;
    products = await _repositories.products.all(query: query, categoryId: selectedCategoryId);
    notifyListeners();
  }

  Future<void> save(Product product) async {
    await _repositories.products.save(product);
    await load();
  }

  Future<void> favorite(Product product) async {
    await _repositories.products.setFavorite(product.id!, !product.isFavorite);
    await load();
  }

  Future<void> archive(Product product) async {
    await _repositories.products.archive(product.id!, true);
    await load();
  }
}
