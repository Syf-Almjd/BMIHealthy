/// Adult BMI categories:
/// below 18.5 underweight, 18.5 to 24.9 healthy weight, 25 to 29.9 overweight,
/// 30 or above obesity. Intervals are exact (no gaps at 24.9 or 29.9).
/// Sources: CDC adult BMI categories (https://www.cdc.gov/bmi/adult-calculator/bmi-categories.html)
/// for all four bands; WHO fact sheet (https://www.who.int/news-room/fact-sheets/detail/obesity-and-overweight)
/// for overweight at 25 or more and obesity at 30 or more.
enum BmiCategory { underweight, normal, overweight, obesity }

BmiCategory bmiCategory(double bmi) {
  if (bmi < 18.5) return BmiCategory.underweight;
  if (bmi < 25) return BmiCategory.normal;
  if (bmi < 30) return BmiCategory.overweight;
  return BmiCategory.obesity;
}

String bmiCategoryLabel(BmiCategory c) {
  switch (c) {
    case BmiCategory.underweight:
      return 'Underweight';
    case BmiCategory.normal:
      return 'Healthy weight';
    case BmiCategory.overweight:
      return 'Overweight';
    case BmiCategory.obesity:
      return 'Obesity';
  }
}

String bmiCategoryImage(BmiCategory c) {
  switch (c) {
    case BmiCategory.underweight:
      return 'assets/BMI/skinny.png';
    case BmiCategory.normal:
      return 'assets/BMI/normal.png';
    case BmiCategory.overweight:
      return 'assets/BMI/overweight.png';
    case BmiCategory.obesity:
      return 'assets/BMI/fat.png';
  }
}

const String bmiScaleText =
    'Adult BMI categories (CDC): below 18.5 is underweight, 18.5 to below 25 is '
    'a healthy weight, 25 to below 30 is overweight, and 30 or above is obesity.';

const String bmiLimitsText =
    'BMI is a screening measure, not a diagnosis. It should be considered with '
    'other factors when assessing health. If you have questions about your BMI, '
    'talk with your health care provider.';

/// Adult categories are shown from age 20, as CDC applies them (adults 20 and older).
/// For 2 through 19, CDC uses sex-specific BMI-for-age percentiles, which this app does not compute,
/// so no category is shown there.
/// Source: https://www.cdc.gov/bmi/child-teen-calculator/index.html
bool showAdultCategory(double age) => age >= 20;

/// BMI before display rounding. Only floating-point noise (beyond 9 decimals)
/// is removed, so exact inputs such as 180 cm / 81 kg give exactly 25.
double bmiRaw(double heightCm, double weightKg) => double.parse(
    (weightKg / heightCm / heightCm * 10000).toStringAsFixed(9));

/// BMI as shown: 2 decimals, but never rounded up onto a category threshold
/// it has not reached (24.996 shows 24.99, not 25.0). Categories use the raw value.
double bmiDisplay(double raw) {
  final rounded = double.parse(raw.toStringAsFixed(2));
  for (final t in const [18.5, 25.0, 30.0]) {
    if (raw < t && rounded >= t) return (raw * 100).floorToDouble() / 100;
  }
  return rounded;
}

const String bmiUnder20Text =
    'Adult BMI categories apply from age 20. For ages 2 through 19, CDC '
    'interprets BMI with sex-specific BMI-for-age percentiles, so no category '
    'is shown here. Use CDC\'s child and teen BMI calculator or ask a health '
    'care provider.';

const String cdcChildBmiUrl =
    'https://www.cdc.gov/bmi/child-teen-calculator/index.html';

const String cdcBmiUrl =
    'https://www.cdc.gov/bmi/adult-calculator/bmi-categories.html';

const String whoBmiUrl =
    'https://www.who.int/news-room/fact-sheets/detail/obesity-and-overweight';
