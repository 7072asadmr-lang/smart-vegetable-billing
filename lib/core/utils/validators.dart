class Validators {
  const Validators._();

  static String? positiveMoney(String? value, {bool allowZero = false}) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null) return 'Enter a valid amount';
    if (allowZero ? parsed < 0 : parsed <= 0) return allowZero ? 'Amount cannot be negative' : 'Amount must be greater than zero';
    return null;
  }

  static String? optionalPhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final clean = text.replaceAll(RegExp(r'[\s+-]'), '');
    if (clean.length < 7 || clean.length > 15 || int.tryParse(clean) == null) return 'Enter a valid mobile number';
    return null;
  }
}
