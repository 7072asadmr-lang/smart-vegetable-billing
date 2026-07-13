class ReportSummary {
  const ReportSummary({
    required this.totalSales,
    required this.totalDiscount,
    required this.invoiceCount,
    required this.averageInvoice,
    required this.highestInvoice,
    required this.lowestInvoice,
    required this.topProduct,
    required this.bestCustomer,
  });

  final double totalSales;
  final double totalDiscount;
  final int invoiceCount;
  final double averageInvoice;
  final double highestInvoice;
  final double lowestInvoice;
  final String topProduct;
  final String bestCustomer;
}
