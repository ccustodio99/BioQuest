import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/settings/settings_store.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/widgets/candy_background.dart';

final settingsStoreProvider = Provider<SettingsStore>((_) => SettingsStore());

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsState>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<SettingsState> {
  @override
  Future<SettingsState> build() {
    final store = ref.watch(settingsStoreProvider);
    return store.loadSettings();
  }

  Future<void> toggleSound(bool enabled) async {
    final store = ref.read(settingsStoreProvider);
    final current = state.value ?? const SettingsState(soundEnabled: true);
    final updated = current.copyWith(soundEnabled: enabled);
    state = AsyncValue.data(updated);
    await store.saveSettings(updated);
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: CandyBackground(
        child: SafeArea(
          child: settingsState.when(
            data: (state) => _SettingsContent(settings: state),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Unable to load settings: ${error.toString()}',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsContent extends ConsumerWidget {
  const _SettingsContent({required this.settings});

  final SettingsState settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                gradient: AppTheme.unlockedStationGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Image.asset(
                    'assets/branding/bioquest_quizpath_icon.png',
                    width: 120,
                    height: 120,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.biotech,
                      color: Colors.white,
                      size: 88,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'BioQuest / Quiz Path',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Offline learning meets exploratory map play.',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Audio',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Sound & music'),
            subtitle: const Text('Mute or unmute all in-app audio clips'),
            value: settings.soundEnabled,
            onChanged: (value) => ref
                .read(settingsControllerProvider.notifier)
                .toggleSound(value),
            tileColor: Colors.white.withOpacity(0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            activeColor: AppTheme.colorScheme.secondary,
          ),
          const SizedBox(height: 24),
          Text(
            'Progress',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Resetting progress clears station masters and unlocks the first station again.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _confirmReset(context, ref),
              icon: const Icon(Icons.restore),
              label: const Text('Reset progress'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white54),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset progress'),
          content: const Text(
            'This will erase all saved progress and unlock the first station again.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await ref.read(progressControllerProvider.notifier).resetProgress();
    await ref.read(selectedWorldIdProvider.notifier).clearSelection();

    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(MapScreen.routeName, (route) => false);
  }
}
