import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences kept on the device: language, theme, image quality
/// and onboarding flag.
class AppSettings extends ChangeNotifier {
  Locale locale = const Locale('en');
  ThemeMode themeMode = ThemeMode.dark;
  bool seenOnboarding = false;
  bool notifications = false;
  bool highQualityImages = true;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      locale = Locale(prefs.getString('lang') ?? 'en');
      themeMode = ThemeMode.values.byName(prefs.getString('theme') ?? 'dark');
      seenOnboarding = prefs.getBool('onboarding') ?? false;
      notifications = prefs.getBool('notifications') ?? false;
      highQualityImages = prefs.getBool('highQualityImages') ?? true;
    } catch (e) {
      debugPrint('Settings load failed: $e');
    }
  }

  Future<void> setLanguage(String code) {
    locale = Locale(code);
    return _save((p) => p.setString('lang', code));
  }

  Future<void> setTheme(ThemeMode mode) {
    themeMode = mode;
    return _save((p) => p.setString('theme', mode.name));
  }

  Future<void> finishOnboarding() {
    seenOnboarding = true;
    return _save((p) => p.setBool('onboarding', true));
  }

  Future<void> setNotifications(bool value) {
    notifications = value;
    return _save((p) => p.setBool('notifications', value));
  }

  Future<void> setHighQualityImages(bool value) {
    highQualityImages = value;
    return _save((p) => p.setBool('highQualityImages', value));
  }

  Future<void> _save(Future<bool> Function(SharedPreferences) write) async {
    notifyListeners();
    try {
      await write(await SharedPreferences.getInstance());
    } catch (e) {
      debugPrint('Settings save failed: $e');
    }
  }
}
