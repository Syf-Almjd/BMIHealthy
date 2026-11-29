import 'package:flutter/material.dart';

import '../config/themes/pal.dart';
import '../data/local/bmi_store.dart';
import '../presentation/Modules/History/HistroyPage.dart';
import '../presentation/Modules/Home/BMICalculator/BMICalculator.dart';

class NavigationController extends StatefulWidget {
  const NavigationController({super.key});

  @override
  State<NavigationController> createState() => _NavigationControllerState();
}

class _NavigationControllerState extends State<NavigationController> {
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    BmiStore.load();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
          index: _selected, children: const [BMICalculator(), HistoryPage()]),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: p.line)),
          child: Row(children: [
            _Item(Icons.monitor_weight_outlined, 'Calculator', _selected == 0,
                () => setState(() => _selected = 0)),
            _Item(Icons.show_chart_rounded, 'History', _selected == 1,
                () => setState(() => _selected = 1)),
          ]),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Item(this.icon, this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final fg = selected ? p.onAccent : p.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? p.accent : Colors.transparent,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 22, color: fg),
                const SizedBox(width: 6),
                ExcludeSemantics(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700, color: fg)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
