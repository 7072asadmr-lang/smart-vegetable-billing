import 'package:flutter_test/flutter_test.dart';
import 'package:smart_vegetable_billing/core/utils/weight.dart';

void main() {
  test('formats common shop weights', () {
    expect(WeightText.format(250), '250g - 1 Pao');
    expect(WeightText.format(500), '500g - 1/2 Kg');
    expect(WeightText.format(750), '750g - 3/4 Kg');
    expect(WeightText.format(1000), '1 Kg');
    expect(WeightText.format(3700), '3.7 Kg');
  });
}

