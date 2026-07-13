import '../core/utils/money.dart';
import '../models/invoice_item.dart';
import '../models/product.dart';

class InvoiceCalculator {
  const InvoiceCalculator();

  InvoiceItem itemFromProduct(Product product, {int quantity = 1000, String unit = 'gram'}) {
    final rate = unit == 'piece' && product.pricePerPiece != null ? product.pricePerPiece! : product.pricePerKg;
    return InvoiceItem(
      productId: product.id!,
      productName: product.name,
      categoryName: product.categoryName,
      quantity: quantity,
      unit: unit,
      rate: Money.clean(rate),
    );
  }

  InvoiceItem applyItemDiscount(InvoiceItem item, double discount) {
    final clean = Money.clean(discount.clamp(0, item.grossAmount));
    return item.copyWith(discount: clean);
  }

  double applyFlatDiscount(double totalBeforeFlatDiscount, double discount) {
    return Money.clean(discount.clamp(0, totalBeforeFlatDiscount));
  }
}
