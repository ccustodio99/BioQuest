import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:bioquest/features/progress/domain/progress.dart';

const progressStorageKey = 'bioquest_progress_v1';

abstract class ProgressStore {
  Future<ProgressState> loadProgress();

  Future<void> saveProgress(ProgressState state);
}

class SharedPreferencesProgressStore implements ProgressStore {
  SharedPreferencesProgressStore({SharedPreferences? sharedPreferences})
    : _prefsFuture = sharedPreferences != null
          ? Future.value(sharedPreferences)
          : SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefsFuture;

  @override
  Future<ProgressState> loadProgress() async {
    final prefs = await _prefsFuture;
    final raw = prefs.getString(progressStorageKey);
    if (raw == null) {
      return ProgressState.empty;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return ProgressState.empty;
      }
      return ProgressState.fromJson(decoded);
    } catch (_) {
      return ProgressState.empty;
    }
  }

  @override
  Future<void> saveProgress(ProgressState state) async {
    final prefs = await _prefsFuture;
    await prefs.setString(progressStorageKey, jsonEncode(state.toJson()));
  }
}
