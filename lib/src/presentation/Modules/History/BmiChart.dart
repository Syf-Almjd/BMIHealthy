import 'package:flutter/material.dart';

import '../../../config/themes/pal.dart';

/// Line chart of saved BMI values, oldest on the left, with the adult band lines
/// (18.5, 25, 30). One accent colour. No extra packages.
class BmiChart extends StatelessWidget {
  final List<double> values;
  const BmiChart({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      label: 'Chart of your last ${values.length} BMI results',
      child: Container(
        key: const Key('bmi_chart'),
        height: 190,
        padding: const EdgeInsets.fromLTRB(12, 14, 14, 10),
        decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.line)),
        child: CustomPaint(size: Size.infinite, painter: _ChartPainter(values, p)),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  final Pal p;
  _ChartPainter(this.values, this.p);

  void _label(Canvas c, String t, Offset o) {
    final tp = TextPainter(
        text: TextSpan(text: t, style: TextStyle(color: p.muted, fontSize: 12)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(c, Offset(o.dx, o.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    const left = 34.0;
    final w = size.width - left;
    var lo = values.reduce((a, b) => a < b ? a : b);
    var hi = values.reduce((a, b) => a > b ? a : b);
    for (final t in const [18.5, 25.0, 30.0]) {
      if (t > lo - 3 && t < hi + 3) {
        if (t < lo) lo = t;
        if (t > hi) hi = t;
      }
    }
    lo -= 1;
    hi += 1;
    double x(int i) => left + w * i / (values.length - 1);
    double y(double v) => size.height - size.height * (v - lo) / (hi - lo);

    final guide = Paint()
      ..color = p.line
      ..strokeWidth = 1;
    for (final t in const [18.5, 25.0, 30.0]) {
      if (t >= lo && t <= hi) {
        canvas.drawLine(Offset(left, y(t)), Offset(size.width, y(t)), guide);
        _label(canvas, t == 25.0 ? '25' : (t == 30.0 ? '30' : '18.5'),
            Offset(0, y(t)));
      }
    }
    final line = Paint()
      ..color = p.accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }
    canvas.drawPath(path, line);
    final dot = Paint()..color = p.accent;
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(Offset(x(i), y(values[i])), 4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) =>
      old.values != values || old.p != p;
}
