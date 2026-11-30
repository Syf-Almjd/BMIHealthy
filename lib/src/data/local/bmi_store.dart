import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/utils/managers/app_constants.dart';
import '../../domain/bmi_entry.dart';

/// Saved results. Same SharedPreferences key and string formats as earlier
/// versions ("22.86" and "22.86|timestamp"), so nobody loses their history.
class BmiStore {
  static final ValueNotifier<List<BmiEntry>> entries = ValueNotifier([]);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(AppConstants.previousBmiList) ?? [];
    entries.value = raw.map(BmiEntry.parse).where((e) => e.value != null).toList();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        AppConstants.previousBmiList, entries.value.map((e) => e.raw).toList());
  }

  static Future<void> add(double bmi, [DateTime? now]) async {
    final e = BmiEntry.parse(BmiEntry.encode(bmi, now ?? DateTime.now()));
    entries.value = [...entries.value, e];
    await _save();
  }

  static Future<void> remove(BmiEntry e) async {
    final list = [...entries.value];
    final i = list.indexWhere((x) => x.raw == e.raw);
    if (i >= 0) list.removeAt(i);
    entries.value = list;
    await _save();
  }

  static Future<void> clear() async {
    entries.value = [];
    await _save();
  }
}
