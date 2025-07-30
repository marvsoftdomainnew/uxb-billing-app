import 'package:billing_app/constants/app_keys.dart';

import '../../services/sharedpreferences_service.dart';

class ItemUnitManager {

  static List<String> defaultUnits = [
    'Piece', 'Kg', 'Gram', 'Litre', 'Millilitre', 'Dozen', 'Meter',
    'Centimeter', 'Inch', 'Foot', 'Packet', 'Box', 'Bag', 'Set', 'Pair',
    'Strip', 'Tablet', 'Bottle', 'Can', 'Bar', 'Bundle', 'Tray', 'Tube',
    'Sachet', 'Carton', 'Roll', 'Jar', 'Cup', 'Bunch', 'Serving', 'Unit'
  ];

  /// Load all units including user-added ones
  static Future<List<String>> loadUnits() async {
    final prefs = await SharedPreferencesService.getInstance();
    final List<String> customUnits = prefs.getStringList(AppKeys.unitKey) ?? [];
    return ['Add Unit', ...customUnits, ...defaultUnits];
  }

  /// Add custom unit and save to SharedPreferences
  static Future<void> addCustomUnit(String unit) async {
    final prefs = await SharedPreferencesService.getInstance();
    final List<String> customUnits = prefs.getStringList(AppKeys.unitKey) ?? [];

    if (!customUnits.contains(unit)) {
      customUnits.insert(0, unit); // Add to top
      await prefs.setStringList(AppKeys.unitKey, customUnits);
    }
  }
}
