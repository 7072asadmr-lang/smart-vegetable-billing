class Customer {
  const Customer({
    this.id,
    this.name = '',
    this.phone = '',
    this.address = '',
    this.notes = '',
    this.totalSpending = 0,
    this.invoiceCount = 0,
    this.lastPurchaseAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? createdAt ?? DateTime.now();

  final int? id;
  final String name;
  final String phone;
  final String address;
  final String notes;
  final double totalSpending;
  final int invoiceCount;
  final DateTime? lastPurchaseAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayName => name.trim().isEmpty ? 'Walk-in Customer' : name.trim();

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'notes': notes.trim(),
        'total_spending': totalSpending,
        'invoice_count': invoiceCount,
        'last_purchase_at': lastPurchaseAt?.millisecondsSinceEpoch,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  factory Customer.fromMap(Map<String, Object?> map) => Customer(
        id: map['id'] as int?,
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        address: map['address'] as String? ?? '',
        notes: map['notes'] as String? ?? '',
        totalSpending: (map['total_spending'] as num? ?? 0).toDouble(),
        invoiceCount: map['invoice_count'] as int? ?? 0,
        lastPurchaseAt: map['last_purchase_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(map['last_purchase_at'] as int),
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
}
