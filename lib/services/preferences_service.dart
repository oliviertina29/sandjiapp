import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _unitsKey = 'units';
  static const String _notificationsKey = 'notifications';
  static const String _favoriteCityKey = 'favoriteCity';

  Future<void> setUnits(String units) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_unitsKey, units);
  }

  Future<String> getUnits() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_unitsKey) ?? 'metric';
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? true;
  }

  Future<void> setFavoriteCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_favoriteCityKey, city);
  }

  Future<String?> getFavoriteCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_favoriteCityKey);
  }
}
