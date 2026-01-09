import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bioquest/features/settings/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads default settings', () async {
    final store = SettingsStore();
    final settings = await store.loadSettings();
    expect(settings.soundEnabled, isTrue);
  });

  test('saves and loads saved value', () async {
    final store = SettingsStore();
    await store.saveSettings(const SettingsState(soundEnabled: false));

    final reloaded = await store.loadSettings();
    expect(reloaded.soundEnabled, isFalse);
  });
}
