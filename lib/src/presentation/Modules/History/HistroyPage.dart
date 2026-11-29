import 'package:flutter/material.dart';

import '../../../config/themes/pal.dart';
import '../../../data/local/bmi_store.dart';
import '../../../domain/bmi_entry.dart';
import '../../Shared/ui.dart';
import 'BmiChart.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<List<BmiEntry>>(
        valueListenable: BmiStore.entries,
        builder: (context, all, _) {
          final recent = all.length > 30 ? all.sublist(all.length - 30) : all;
          final shown = recent.reversed.toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
            children: [
              const PageHeader(title: 'History', subtitle: 'Your saved results'),
              const SizedBox(height: 20),
              if (all.isEmpty)
                Container(
                  key: const Key('history_empty'),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: p.line)),
                  child: Text(
                      'No results yet. Calculate your BMI and it is saved here.',
                      style: TextStyle(fontSize: 16, color: p.muted, height: 1.4)),
                )
              else ...[
                if (recent.length >= 2) ...[
                  BmiChart(values: recent.map((e) => e.value!).toList()),
                  const SizedBox(height: 8),
                  Text(
                      'Guide lines at 18.5, 25 and 30 are adult bands (CDC, age 20 and over). Only adult results are saved. Results saved before this update may include other ages.',
                      key: const Key('chart_note'),
                      style: TextStyle(fontSize: 13, color: p.muted, height: 1.4)),
                  const SizedBox(height: 16),
                ],
                for (final e in shown) _Row(entry: e),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('clear_all'),
                  onPressed: () => _confirmClear(context),
                  child: Text('Clear all',
                      style: TextStyle(color: p.muted, fontWeight: FontWeight.w600)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
              title: const Text('Clear all results?'),
              content: const Text('This removes every saved result.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Clear')),
              ],
            ));
    if (ok == true) await BmiStore.clear();
  }
}

class _Row extends StatelessWidget {
  final BmiEntry entry;
  const _Row({required this.entry});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line)),
      child: Row(children: [
        Text(entry.value!.toStringAsFixed(1),
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: p.text)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(entry.dateLabel ?? 'Earlier result',
              style: TextStyle(fontSize: 14, color: p.muted)),
        ),
        Semantics(
          button: true,
          label: 'Delete result',
          child: IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: p.muted),
            iconSize: 24,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: () => BmiStore.remove(entry),
          ),
        ),
      ]),
    );
  }
}
