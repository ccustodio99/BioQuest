import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/map_screen.dart';
import 'package:bioquest/features/map/world_map_models.dart';
import 'package:bioquest/features/map/world_map_theme.dart';
import 'package:bioquest/features/map/widgets/world_map_header_hud.dart'
    show WorldMapProgressBar, WorldMapStatCard;
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/settings/settings_store.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/shared/widgets/background_scrim.dart';
import 'package:bioquest/shared/widgets/candy_background.dart'
    show PositionedCandySpark, PositionedGlowingOrb;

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
    final worldState = ref.watch(worldProvider);
    final progressState = ref.watch(progressControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: BackgroundScrim(
        gradient: worldMapBackgroundGradient,
        backgroundOpacity: 0.0,
        scrimOpacity: 0.42,
        vignetteOpacity: 0.52,
        decorations: const _SettingsDecorations(),
        child: SafeArea(
          child: settingsState.when(
            data: (settings) => _SettingsBody(
              settings: settings,
              worldAsync: worldState,
              progressAsync: progressState,
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => _SettingsError(
              message: 'Unable to load settings: ${error.toString()}',
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsBody extends ConsumerWidget {
  const _SettingsBody({
    required this.settings,
    required this.worldAsync,
    required this.progressAsync,
  });

  final SettingsState settings;
  final AsyncValue<World> worldAsync;
  final AsyncValue<ProgressState> progressAsync;

  static const _emptySummary = WorldMapProgressSummary(
    completedCount: 0,
    totalStars: 0,
    totalStations: 0,
  );

  static const _loadingZone = ZoneDefinition(
    label: 'Map loading',
    startIndex: 0,
    endIndex: 0,
    color: Color(0xFF7CF3D8),
    spriteAsset: 'assets/sprites/unit_cells/cell_theory_icon.png',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final world = worldAsync.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final progress = progressAsync.maybeWhen(
      data: (value) => value,
      orElse: () => ProgressState.empty,
    );
    final summary = world != null
        ? WorldMapProgressSummary.from(world: world, progress: progress)
        : _emptySummary;
    final zones = world != null
        ? resolveZoneDefinitions(world)
        : <ZoneDefinition>[];
    final currentZone = world != null
        ? currentZoneForProgress(world, progress, zones)
        : _loadingZone;
    final title = world?.title ?? 'BioQuest';
    final subtitle = world?.subtitle ?? 'Exploring the map...';
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BioCandyPanel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WorldMapProgressBar(value: summary.completionRatio),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CandyIconButton(
                      icon: Icons.arrow_back_ios_new,
                      tooltip: 'Back',
                      size: 40,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Settings',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    BioBadge(
                      label: 'Current Zone',
                      value: currentZone.label,
                      icon: Icons.map_outlined,
                      gradient: LinearGradient(
                        colors: [
                          currentZone.color.withOpacity(0.85),
                          currentZone.color.withOpacity(0.3),
                        ],
                      ),
                    ),
                    BioBadge(
                      label: 'Completion',
                      value: '${summary.progressPercent}%',
                      icon: Icons.auto_graph,
                      gradient: AppTheme.worldInfoGradient,
                    ),
                    BioBadge(
                      label: 'Audio',
                      value: settings.soundEnabled ? 'On' : 'Muted',
                      icon: Icons.volume_up,
                      gradient: AppTheme.primaryCtaGradient,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    WorldMapStatCard(
                      size: 72,
                      label: 'Stars',
                      value: summary.totalStars.toString(),
                      helper: '/',
                      accent: const Color(0xFFFFD770),
                      asset: 'assets/sprites/unit_metabolism/atp_token_gem.png',
                    ),
                    const SizedBox(width: 12),
                    WorldMapStatCard(
                      size: 72,
                      label: 'Stations',
                      value: summary.completedCount.toString(),
                      helper: '/',
                      accent: const Color(0xFF7CF3D8),
                      asset:
                          'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Audio',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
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
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          BioCandyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resetting progress clears all station scores and unlocks the first station again.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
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
          const SizedBox(height: 24),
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

class _SettingsError extends StatelessWidget {
  const _SettingsError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ),
    );
  }
}

class _SettingsDecorations extends StatelessWidget {
  const _SettingsDecorations();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: const [
        PositionedGlowingOrb(
          alignment: Alignment(-0.85, -0.35),
          size: 140,
          color: Color(0xFFE7B4FF),
          blur: 28,
        ),
        PositionedGlowingOrb(
          alignment: Alignment(0.8, -0.6),
          size: 120,
          color: Color(0xFF6BF2CC),
          blur: 32,
        ),
        PositionedGlowingOrb(
          alignment: Alignment(0.4, 0.7),
          size: 180,
          color: Color(0xFFFFC365),
          blur: 38,
        ),
        PositionedCandySpark(
          alignment: Alignment(-0.2, -0.1),
          size: 34,
          opacity: 0.4,
        ),
        PositionedCandySpark(
          alignment: Alignment(0.6, 0.25),
          size: 26,
          opacity: 0.35,
        ),
        PositionedCandySpark(
          alignment: Alignment(0.1, 0.8),
          size: 28,
          opacity: 0.3,
        ),
      ],
    );
  }
}
