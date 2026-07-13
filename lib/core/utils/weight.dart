class WeightText {
  const WeightText._();

  static String format(int grams, {String unit = 'gram'}) {
    if (unit != 'gram' && unit != 'kg') return '$grams ${_unitLabel(unit, grams)}';
    switch (grams) {
      case 125:
        return '125g';
      case 250:
        return '250g - 1 Pao';
      case 500:
        return '500g - 1/2 Kg';
      case 750:
        return '750g - 3/4 Kg';
      case 1000:
        return '1 Kg';
      default:
        if (grams > 1000) {
          final kg = grams / 1000;
          final text = kg.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
          return '${text} Kg';
        }
        return '${grams}g';
    }
  }

  static String _unitLabel(String unit, int amount) => amount == 1 ? unit : '${unit}s';
}


