import 'package:bmihealthy/src/data/local/bmi_store.dart';
import 'package:bmihealthy/src/domain/bmi_calc.dart';
import 'package:bmihealthy/src/domain/bmi_category.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('bad input never throws and gives a message per field', () {
    for (final s in ['', '.', '1.5.2', 'abc', '-3', '0']) {
      final c = checkBmi(height: s, weight: '70', age: '30', imperial: false);
      expect(c.ok, isFalse, reason: 'height "$s"');
      expect(c.heightError, isNotNull);
    }
    expect(checkBmi(height: '170', weight: '0', age: '30', imperial: false).weightError, isNotNull);
    expect(checkBmi(height: '170', weight: '70', age: '', imperial: false).ageError, isNotNull);
  });

  test('comma decimals and imperial work', () {
    final m = checkBmi(height: '180', weight: '81,0', age: '30', imperial: false);
    expect(m.result!.bmi, 25.0);
    expect(m.result!.category, BmiCategory.overweight);
    final i = checkBmi(height: '70', weight: '154', age: '30', imperial: true);
    expect(i.ok, isTrue);
    expect(i.result!.bmi, closeTo(22.1, 0.05));
  });

  test('adult categories only from 20 (CDC); 2 to 19 get no category', () {
    for (final a in ['12', '18', '19']) {
      expect(checkBmi(height: '170', weight: '70', age: a, imperial: false).result!.adult, isFalse, reason: 'age $a');
    }
    expect(checkBmi(height: '170', weight: '70', age: '20', imperial: false).result!.adult, isTrue);
  });

  test('store keeps old entries, adds dated ones, allows equal values', () async {
    SharedPreferences.setMockInitialValues({
      'previousBmiList': ['21.5', '22.86|2026-11-01T10:00:00.000']
    });
    await BmiStore.load();
    expect(BmiStore.entries.value.length, 2);
    await BmiStore.add(22.86, DateTime(2026, 11, 29, 9, 5));
    await BmiStore.add(22.86, DateTime(2026, 11, 29, 9, 6));
    expect(BmiStore.entries.value.length, 4);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('previousBmiList')!.first, '21.5');
    await BmiStore.remove(BmiStore.entries.value.first);
    expect(BmiStore.entries.value.length, 3);
  });
}
