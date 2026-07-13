import 'package:flutter/material.dart';

import '../models/invoice.dart';
import '../models/report_summary.dart';
import '../repositories/repository_bundle.dart';
import '../services/report_service.dart';

class HistoryProvider extends ChangeNotifier {
  HistoryProvider(this._repositories);
  final RepositoryBundle _repositories;
  final ReportService _reportService = const ReportService();

  List<Invoice> invoices = [];
  bool loading = true;
  bool newestFirst = true;
  String query = '';

  ReportSummary get summary => _reportService.summarize(invoices);

  Future<void> load({DateTime? from, DateTime? to}) async {
    loading = true;
    notifyListeners();
    invoices = await _repositories.invoices.all(query: query, newestFirst: newestFirst, from: from, to: to);
    loading = false;
    notifyListeners();
  }

  Future<void> search(String value) async {
    query = value;
    await load();
  }

  Future<void> toggleSort() async {
    newestFirst = !newestFirst;
    await load();
  }

  Future<void> delete(Invoice invoice) async {
    if (invoice.id == null) return;
    await _repositories.invoices.delete(invoice.id!);
    await load();
  }
}
