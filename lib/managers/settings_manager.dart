import 'package:shared_preferences/shared_preferences.dart';

class SettingsManager {
  bool soundEnabled = true;
  bool musicEnabled = true;
  
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    soundEnabled = prefs.getBool('soundEnabled') ?? true;
    musicEnabled = prefs.getBool('musicEnabled') ?? true;
  }
  
  Future<void> saveSoundEnabled(bool value) async {
    soundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', value);
  }
  
  Future<void> saveMusicEnabled(bool value) async {
    musicEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('musicEnabled', value);
  }
}
