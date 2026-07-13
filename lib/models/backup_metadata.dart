class BackupMetadata {
  const BackupMetadata({
    required this.path,
    required this.createdAt,
    required this.invoiceCount,
    required this.productCount,
    required this.sizeBytes,
  });

  final String path;
  final DateTime createdAt;
  final int invoiceCount;
  final int productCount;
  final int sizeBytes;
}
