import 'bmi_category.dart';
import 'bmi_entry.dart';

class BmiResult {
  final double bmi; // as displayed
  final double raw;
  final double age;
  BmiResult(this.bmi, this.raw, this.age);
  BmiCategory get category => bmiCategory(raw);
  bool get adult => showAdultCategory(age);
}

/// Result of reading the three fields: either a result or one message per field.
class BmiCheck {
  final BmiResult? result;
  final String? heightError, weightError, ageError;
  const BmiCheck({this.result, this.heightError, this.weightError, this.ageError});
  bool get ok => result != null;
}

double? parseNumber(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (t.isEmpty || !RegExp(r'^\d+(\.\d+)?$').hasMatch(t)) return null;
  return double.tryParse(t);
}

/// Reads the fields. Never throws. Imperial = inches and pounds.
BmiCheck checkBmi(
    {required String height,
    required String weight,
    required String age,
    required bool imperial}) {
  final h = parseNumber(height), w = parseNumber(weight), a = parseNumber(age);
  String? he, we, ae;
  final hCm = h == null ? null : (imperial ? h * cmPerInch : h);
  final wKg = w == null ? null : (imperial ? w * kgPerPound : w);
  if (h == null) {
    he = 'Enter your height as a number';
  } else if (hCm! < 50 || hCm > 250) {
    he = imperial ? 'Height should be 20 to 98 in' : 'Height should be 50 to 250 cm';
  }
  if (w == null) {
    we = 'Enter your weight as a number';
  } else if (wKg! < 10 || wKg > 500) {
    we = imperial ? 'Weight should be 22 to 1100 lb' : 'Weight should be 10 to 500 kg';
  }
  if (a == null) {
    ae = 'Enter your age in years';
  } else if (a < 2 || a > 120) {
    ae = 'Enter an age from 2 to 120';
  }
  if (he != null || we != null || ae != null) {
    return BmiCheck(heightError: he, weightError: we, ageError: ae);
  }
  final raw = bmiRaw(hCm!, wKg!);
  return BmiCheck(result: BmiResult(bmiDisplay(raw), raw, a!));
}
