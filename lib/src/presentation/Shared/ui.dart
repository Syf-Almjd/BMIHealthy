import 'package:flutter/material.dart';

import '../../config/themes/pal.dart';
import '../Modules/Theme/theme_reveal.dart';

/// Page title row with the theme toggle on the right.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const PageHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Row(children: [
      Expanded(
        child: Semantics(container: true, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w800, color: p.text)),
          if (subtitle != null)
            Text(subtitle!, style: TextStyle(fontSize: 15, color: p.muted)),
        ])),
      ),
      Semantics(container: true, child: const ThemeToggle()),
    ]);
  }
}
