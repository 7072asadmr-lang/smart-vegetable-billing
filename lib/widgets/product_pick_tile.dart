import 'package:flutter/material.dart';

import '../core/utils/money.dart';
import '../models/product.dart';

class ProductPickTile extends StatelessWidget {
  const ProductPickTile({super.key, required this.product, required this.onAdd, required this.onFavorite});

  final Product product;
  final VoidCallback onAdd;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onAdd,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                child: Text(product.name.characters.first.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    Text('${product.categoryName} - ${Money.format(product.pricePerKg)} / Kg'),
                  ],
                ),
              ),
              IconButton(onPressed: onFavorite, icon: Icon(product.isFavorite ? Icons.star : Icons.star_border), tooltip: 'Favorite'),
              IconButton.filled(onPressed: onAdd, icon: const Icon(Icons.add), tooltip: 'Add'),
            ],
          ),
        ),
      ),
    );
  }
}
