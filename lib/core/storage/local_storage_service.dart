import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class LocalStorageService {
  LocalStorageService._();

  static const _keyDeviceKey = 'device_key';
  static const _keyNeighborhoodId = 'selected_neighborhood_id';
  static const _keyNeighborhoodName = 'selected_neighborhood_name';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _ensureDeviceKey();
  }

  static Future<void> _ensureDeviceKey() async {
    if (_prefs!.getString(_keyDeviceKey) == null) {
      final key = const Uuid().v4();
      await _prefs!.setString(_keyDeviceKey, key);
    }
  }

  static String get deviceKey => _prefs?.getString(_keyDeviceKey) ?? const Uuid().v4();

  static int? get selectedNeighborhoodId => _prefs?.getInt(_keyNeighborhoodId);

  static String? get selectedNeighborhoodName =>
      _prefs?.getString(_keyNeighborhoodName);

  static Future<void> saveSelectedNeighborhood({
    required int id,
    required String name,
  }) async {
    await _prefs?.setInt(_keyNeighborhoodId, id);
    await _prefs?.setString(_keyNeighborhoodName, name);
  }

  static Future<void> clearSelectedNeighborhood() async {
    await _prefs?.remove(_keyNeighborhoodId);
    await _prefs?.remove(_keyNeighborhoodName);
  }
}
