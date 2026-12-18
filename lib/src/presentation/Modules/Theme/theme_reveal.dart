import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/themes/pal.dart';
import '../../Cubits/theme_bloc/theme_bloc.dart';
import '../../Cubits/theme_bloc/theme_event.dart';

/// Switches theme with a circle that grows from the toggle button.
/// A picture of the old screen is drawn over the new one, with a growing round hole.
class ThemeReveal {
  static final GlobalKey boundaryKey = GlobalKey();
  static bool _running = false;

  static Future<void> run(
      BuildContext context, Offset center, VoidCallback change) async {
    final overlay = Overlay.of(context);
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (_running || boundary == null) {
      change();
      return;
    }
    _running = true;
    ui.Image? image;
    try {
      image = await boundary.toImage(
          pixelRatio: MediaQuery.of(context).devicePixelRatio);
    } catch (_) {
      image = null;
    }
    if (image == null) {
      _running = false;
      change();
      return;
    }
    late OverlayEntry entry;
    entry = OverlayEntry(
        builder: (_) => _RevealOverlay(
            image: image!,
            center: center,
            onDone: () {
              entry.remove();
              _running = false;
            }));
    overlay.insert(entry);
    change();
  }
}

class _RevealOverlay extends StatefulWidget {
  final ui.Image image;
  final Offset center;
  final VoidCallback onDone;
  const _RevealOverlay(
      {required this.image, required this.center, required this.onDone});
  @override
  State<_RevealOverlay> createState() => _RevealOverlayState();
}

class _RevealOverlayState extends State<_RevealOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    })
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(
              painter: _HolePainter(widget.image, widget.center,
                  Curves.easeInOutCubic.transform(_c.value))),
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  final ui.Image image;
  final Offset center;
  final double t;
  _HolePainter(this.image, this.center, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final far = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height)
    ].map((o) => (o - center).distance).reduce(math.max);
    final hole = Path()
      ..addOval(Rect.fromCircle(center: center, radius: far * t));
    final full = Path()..addRect(Offset.zero & size);
    canvas.clipPath(Path.combine(PathOperation.difference, full, hole));
    canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        Paint());
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.t != t;
}

/// Round sun/moon button. Sits in the page header.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: dark ? 'Switch to light theme' : 'Switch to dark theme',
      child: Material(
        color: p.card,
        shape: CircleBorder(side: BorderSide(color: p.line)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            final box = context.findRenderObject() as RenderBox;
            final c = box.localToGlobal(box.size.center(Offset.zero));
            ThemeReveal.run(context, c, () {
              SharedPreferences.getInstance()
                  .then((sp) => sp.setBool('dark_mode', !dark));
              context.read<ThemeBloc>().add(ThemeEventChange(
                  dark ? ThemeEventType.toggleLight : ThemeEventType.toggleDark));
            });
          },
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                color: p.text,
                size: 24),
          ),
        ),
      ),
    );
  }
}
