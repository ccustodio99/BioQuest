import 'package:shared_preferences/shared_preferences.dart';

final class SettingsState {
  const SettingsState({required this.soundEnabled});

  final bool soundEnabled;

  SettingsState copyWith({bool? soundEnabled}) {
    return SettingsState(soundEnabled: soundEnabled ?? this.soundEnabled);
  }
}

class SettingsStore {
  SettingsStore({SharedPreferences? sharedPreferences})
    : _prefsFuture = sharedPreferences != null
          ? Future.value(sharedPreferences)
          : SharedPreferences.getInstance();

  static const soundPreferenceKey = 'bioquest_settings_sound_enabled';

  final Future<SharedPreferences> _prefsFuture;

  Future<SettingsState> loadSettings() async {
    final prefs = await _prefsFuture;
    final soundEnabled = prefs.getBool(soundPreferenceKey);
    return SettingsState(soundEnabled: soundEnabled ?? true);
  }

  Future<void> saveSettings(SettingsState state) async {
    final prefs = await _prefsFuture;
    await prefs.setBool(soundPreferenceKey, state.soundEnabled);
  }

  Future<void> clear() async {
    final prefs = await _prefsFuture;
    await prefs.remove(soundPreferenceKey);
  }
}
