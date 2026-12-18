import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../../config/themes/pal.dart';
import '../../../../data/local/bmi_store.dart';
import '../../../../domain/bmi_calc.dart';
import '../../../../domain/bmi_category.dart';
import '../../../../domain/bmi_entry.dart';
import '../../../Ads/ad_helper.dart';
import '../../../Shared/ui.dart';

class BMICalculator extends StatefulWidget {
  const BMICalculator({super.key});

  @override
  State<BMICalculator> createState() => _BMICalculatorState();
}

class _BMICalculatorState extends State<BMICalculator> {
  final _h = TextEditingController(), _w = TextEditingController(), _a = TextEditingController();
  bool _imperial = false;
  BmiCheck? _check;
  BmiResult? _result;
  BannerAd? _ad;
  int _adWidth = 0;
  final _scroll = ScrollController();
  final _resultKey = GlobalKey();
  final _calcKey = GlobalKey();

  @override
  void dispose() {
    _ad?.dispose();
    _scroll.dispose();
    _h.dispose();
    _w.dispose();
    _a.dispose();
    super.dispose();
  }

  Future<void> _loadAd(int width) async {
    if (_adWidth == width) return;
    _adWidth = width;
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _ad = ad as BannerAd);
        },
        onAdFailedToLoad: (ad, e) => ad.dispose(),
      ),
    ).load();
  }

  static String _num(double v) {
    final t = v.toStringAsFixed(1);
    return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
  }

  /// Converts what is typed to the new unit, so 170 cm becomes 66.9 in.
  void _convert(TextEditingController c, double factor) {
    final v = parseNumber(c.text);
    if (v != null) c.text = _num(v * factor);
  }

  void _setUnit(bool imperial) {
    if (imperial == _imperial) return;
    if (imperial) {
      _convert(_h, 1 / cmPerInch);
      _convert(_w, 1 / kgPerPound);
    } else {
      _convert(_h, cmPerInch);
      _convert(_w, kgPerPound);
    }
    setState(() {
      _imperial = imperial;
      _check = null;
      _result = null;
    });
  }

  /// After a first Calculate, errors follow the fields as they are edited.
  void _edited(String _) {
    if (_check == null && _result == null) return;
    final c = checkBmi(
        height: _h.text, weight: _w.text, age: _a.text, imperial: _imperial);
    setState(() {
      _check = c.ok ? null : BmiCheck(heightError: c.heightError, weightError: c.weightError, ageError: c.ageError);
      _result = null;
    });
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    final c = checkBmi(
        height: _h.text, weight: _w.text, age: _a.text, imperial: _imperial);
    setState(() {
      _check = c;
      _result = c.result;
    });
    // History and its chart use adult bands, so only adult results (20+) are saved.
    if (c.result != null && c.result!.adult) BmiStore.add(c.result!.bmi);
    // Bring the result (or the first error) into view so it is never hidden below the fold.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = c.result != null ? _resultKey.currentContext : null;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            alignment: 0.03, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      } else if (_calcKey.currentContext != null) {
        // Errors: keep the fields and the Calculate button fully on screen.
        Scrollable.ensureVisible(_calcKey.currentContext!,
            alignment: 1.0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final w = MediaQuery.of(context).size.width.truncate() - 32;
    _loadAd(w);
    final r = _result;
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Expanded(
      child: ListView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, 24 + MediaQuery.of(context).viewInsets.bottom),
        children: [
          const PageHeader(title: 'BMI', subtitle: 'Body mass index calculator'),
          const SizedBox(height: 20),
          _Units(
              imperial: _imperial,
              onChanged: _setUnit),
          const SizedBox(height: 16),
          _Field(
              fieldKey: const Key('height_field'),
              controller: _h,
              label: _imperial ? 'Height (in)' : 'Height (cm)',
              error: _check?.heightError,
              onChanged: _edited),
          const SizedBox(height: 12),
          _Field(
              fieldKey: const Key('weight_field'),
              controller: _w,
              label: _imperial ? 'Weight (lb)' : 'Weight (kg)',
              error: _check?.weightError,
              onChanged: _edited),
          const SizedBox(height: 12),
          _Field(
              fieldKey: const Key('age_field'),
              controller: _a,
              label: 'Age (years)',
              error: _check?.ageError,
              whole: true,
              onChanged: _edited),
          const SizedBox(height: 20),
          SizedBox(
            key: _calcKey,
            height: 56,
            child: FilledButton(
              key: const Key('calculate_button'),
              style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  shape: const StadiumBorder(),
                  textStyle:
                      const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              onPressed: _calculate,
              child: const Text('Calculate'),
            ),
          ),
          if (r != null) ...[
            const SizedBox(height: 20),
            KeyedSubtree(key: _resultKey, child: _ResultCard(r)),
          ],
        ],
      ),
        ),
        // The banner has its own reserved row above the bottom bar, so nothing scrolls under it.
        if (_ad != null)
          Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: SizedBox(
                  width: _ad!.size.width.toDouble(),
                  height: _ad!.size.height.toDouble(),
                  child: AdWidget(ad: _ad!))),
      ]),
    );
  }
}

class _Units extends StatelessWidget {
  final bool imperial;
  final ValueChanged<bool> onChanged;
  const _Units({required this.imperial, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    Widget chip(String label, bool value) {
      final sel = imperial == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: sel,
          label: label,
          child: Material(
            color: sel ? p.accent : Colors.transparent,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onChanged(value),
              child: SizedBox(
                height: 44,
                child: Center(
                    child: ExcludeSemantics(
                        child: Text(label,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: sel ? p.onAccent : p.muted)))),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      key: const Key('unit_toggle'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: p.line)),
      child: Row(children: [chip('Metric', false), chip('Imperial', true)]),
    );
  }
}

class _Field extends StatelessWidget {
  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String? error;
  final bool whole;
  final ValueChanged<String>? onChanged;
  const _Field(
      {required this.fieldKey,
      required this.controller,
      required this.label,
      this.error,
      this.whole = false,
      this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return TextField(
      key: fieldKey,
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(decimal: !whole),
      style: TextStyle(fontSize: 18, color: p.text),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: p.muted),
        errorText: error,
        errorStyle: TextStyle(color: p.text, fontWeight: FontWeight.w600),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: p.text, width: 1.6)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: p.text, width: 1.6)),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final BmiResult r;
  const _ResultCard(this.r);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final cat = r.category;
    return Container(
      key: const Key('result_card'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: p.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Your BMI', style: TextStyle(fontSize: 14, color: p.muted)),
        Text(r.bmi.toStringAsFixed(1),
            key: const Key('bmi_value'),
            style: TextStyle(
                fontSize: 56, fontWeight: FontWeight.w800, color: p.text)),
        if (r.adult) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
                color: p.accent, borderRadius: BorderRadius.circular(20)),
            child: Text(bmiCategoryLabel(cat),
                key: const Key('bmi_category'),
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, color: p.onAccent)),
          ),
          const SizedBox(height: 16),
          _Scale(r.raw),
          const SizedBox(height: 14),
          Text(bmiScaleText,
              key: const Key('bmi_scale'),
              style: TextStyle(fontSize: 14, color: p.muted, height: 1.4)),
        ] else
          Text(bmiUnder20Text,
              key: const Key('bmi_under20'),
              style: TextStyle(fontSize: 15, color: p.text, height: 1.4)),
        const SizedBox(height: 8),
        Text(bmiLimitsText,
            key: const Key('bmi_limits'),
            style: TextStyle(fontSize: 14, color: p.muted, height: 1.4)),
        const SizedBox(height: 10),
        Text(
            r.adult
                ? 'Saved to your history'
                : 'Not saved: history compares results with adult bands',
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, color: p.accent)),
      ]),
    );
  }
}

/// Four-band bar (under 18.5, 18.5 to 25, 25 to 30, 30 and over) with a marker.
class _Scale extends StatelessWidget {
  final double bmi;
  const _Scale(this.bmi);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    const lo = 15.0, hi = 40.0;
    final pos = ((bmi - lo) / (hi - lo)).clamp(0.0, 1.0);
    return LayoutBuilder(builder: (context, c) {
      double seg(double a, double b) => c.maxWidth * (b - a) / (hi - lo);
      return Semantics(
        label: 'BMI scale',
        child: SizedBox(
          height: 18,
          width: c.maxWidth,
          child: Stack(clipBehavior: Clip.none, children: [
            Row(children: [
              for (final s in [
                [lo, 18.5, 0.25],
                [18.5, 25.0, 0.55],
                [25.0, 30.0, 0.35],
                [30.0, hi, 0.2],
              ])
                Container(
                    width: seg(s[0], s[1]),
                    height: 8,
                    margin: const EdgeInsets.only(top: 5),
                    color: p.accent.withOpacity(s[2])),
            ]),
            Positioned(
                left: c.maxWidth * pos - 7,
                top: 2,
                child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                        color: p.text,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.bg, width: 2)))),
          ]),
        ),
      );
    });
  }
}
