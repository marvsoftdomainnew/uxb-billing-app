import 'package:uxb/constants/app_keys.dart';

import '../../services/sharedpreferences_service.dart';

class ItemUnitManager {
  static List<String> defaultUnits = [
    'Piece', 'Kg', 'Gram', 'Litre', 'Dozen', 'Meter', 'Inch', 'Foot',
    'Bag', 'Set', 'Pair', 'Strip', 'Can', 'Bar', 'Tray', 'Tube',
    'Roll', 'Jar', 'Cup', 'Bunch', 'Unit'
  ];

  /// Load all units including user-added ones (no duplicates)
  static Future<List<String>> loadUnits() async {
    final prefs = await SharedPreferencesService.getInstance();
    final List<String> customUnits =
        prefs.getStringList(AppKeys.unitKey) ?? [];

    // ✅ Remove duplicates using Set
    final mergedUnits = {
      ...customUnits,
      ...defaultUnits,
    }.toList();

    return ['Add Unit', ...mergedUnits];
  }

  /// Add custom unit and save to SharedPreferences
  static Future<void> addCustomUnit(String unit) async {
    final prefs = await SharedPreferencesService.getInstance();
    final List<String> customUnits =
        prefs.getStringList(AppKeys.unitKey) ?? [];

    if (!customUnits.contains(unit)) {
      customUnits.insert(0, unit); // Add to top
      await prefs.setStringList(AppKeys.unitKey, customUnits);
    }
  }
}