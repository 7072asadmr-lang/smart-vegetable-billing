import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/money.dart';
import '../../models/customer.dart';
import '../../repositories/repository_bundle.dart';
import '../../widgets/app_page.dart';
import '../../widgets/empty_state.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  var customers = <Customer>[];
  var loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load([String query = '']) async {
    final repo = context.read<RepositoryBundle>().customers;
    customers = await repo.all(query: query);
    loading = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Customers',
      child: Column(
        children: [
          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search customers'), onChanged: _load),
          const SizedBox(height: 12),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : customers.isEmpty
                    ? const EmptyState(icon: Icons.people, title: 'No customers yet')
                    : ListView.separated(
                        itemCount: customers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final c = customers[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.person),
                              title: Text(c.displayName, style: const TextStyle(fontWeight: FontWeight.w900)),
                              subtitle: Text('${c.phone}  Orders: ${c.invoiceCount}'),
                              trailing: Text(Money.format(c.totalSpending), style: const TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
