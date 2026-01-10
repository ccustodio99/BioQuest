import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/settings/settings_store.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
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
            child: BioCandyPanel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              gradient: AppTheme.unlockedStationGradient,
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
          BioCandyPanel(
            padding: EdgeInsets.zero,
            child: _SettingsToggleTile(
              title: 'Sound & music',
              subtitle: 'Mute or unmute all in-app audio clips',
              value: settings.soundEnabled,
              onChanged: (value) => ref
                  .read(settingsControllerProvider.notifier)
                  .toggleSound(value),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Progress',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          BioCandyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resetting progress clears all station scores and unlocks the first station again.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: CandyPillButton(
                    label: 'Reset progress',
                    icon: Icons.restore,
                    onPressed: () => _confirmReset(context, ref),
                  ),
                ),
              ],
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
            'This clears all station progress, stars, boosters, and daily challenge streaks. '
            'The first station will be unlocked again. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset now'),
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

class _SettingsToggleTile extends StatelessWidget {
  const _SettingsToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeColor: AppTheme.colorScheme.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
