import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/data/progress_store.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/settings/settings_store.dart';

class _TrackingProgressStore implements ProgressStore {
  ProgressState _state = ProgressState.empty;
  bool resetCalled = false;

  @override
  Future<ProgressState> loadProgress() async => _state;

  @override
  Future<void> saveProgress(ProgressState state) async {
    resetCalled = true;
    _state = state;
  }

  ProgressState get lastSaved => _state;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sound toggle persists choice', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(child: const MaterialApp(home: SettingsScreen())),
    );

    await tester.pumpAndSettle();

    final switchTile = find.byType(SwitchListTile);
    expect(switchTile, findsOneWidget);

    await tester.tap(switchTile);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(SettingsStore.soundPreferenceKey), isFalse);
  });

  testWidgets('reset progress clears store and returns to map', (
    WidgetTester tester,
  ) async {
    final store = _TrackingProgressStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [progressStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          initialRoute: SettingsScreen.routeName,
          routes: {
            SettingsScreen.routeName: (_) => const SettingsScreen(),
            MapScreen.routeName: (_) =>
                const Scaffold(body: Center(child: Text('Map Screen'))),
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset progress'));
    await tester.pumpAndSettle();

    expect(find.text('Reset progress'), findsWidgets);

    await tester.tap(find.text('Reset').last);
    await tester.pumpAndSettle();

    expect(store.resetCalled, isTrue);
    expect(store.lastSaved, ProgressState.empty);
    expect(find.text('Map Screen'), findsOneWidget);
  });
}
