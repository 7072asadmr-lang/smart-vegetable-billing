import '../database/app_database.dart';
import 'category_repository.dart';
import 'customer_repository.dart';
import 'invoice_repository.dart';
import 'product_repository.dart';
import 'settings_repository.dart';

class RepositoryBundle {
  RepositoryBundle(AppDatabase database)
      : categories = CategoryRepository(database),
        products = ProductRepository(database),
        customers = CustomerRepository(database),
        invoices = InvoiceRepository(database),
        settings = SettingsRepository(database);

  final CategoryRepository categories;
  final ProductRepository products;
  final CustomerRepository customers;
  final InvoiceRepository invoices;
  final SettingsRepository settings;
}
