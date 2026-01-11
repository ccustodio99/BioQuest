import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/flame/bioquest_map_game.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/station/station_preview_screen.dart';
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';
import 'package:bioquest/features/worlds/world_select_screen.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.enableIdleAnimations = true});

  static const routeName = '/map';
  final bool enableIdleAnimations;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);
    final world = worldAsync.asData?.value;
    final mapTitle = world != null ? '${world.title} Map' : 'BioQuest Map';
    final mediaQuery = MediaQuery.of(context);
    final reduceMotion =
        mediaQuery.disableAnimations || mediaQuery.accessibleNavigation;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppTheme.appBarGradient),
          child: const SizedBox.expand(),
        ),
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: _brandIcon(context),
        ),
        title: Text(
          mapTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            letterSpacing: 0.4,
          ),
        ),
        actions: [
          CandyIconButton(
            icon: Icons.public,
            tooltip: 'Select world',
            gradient: AppTheme.unlockedStationGradient,
            onPressed: () =>
                Navigator.of(context).pushNamed(WorldSelectScreen.routeName),
          ),
          const SizedBox(width: 8),
          CandyIconButton(
            icon: Icons.local_fire_department,
            tooltip: 'Daily challenge',
            gradient: AppTheme.worldInfoGradient,
            showBadge: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(DailyChallengeScreen.routeName),
          ),
          const SizedBox(width: 8),
          CandyIconButton(
            icon: Icons.settings,
            tooltip: 'Settings',
            gradient: AppTheme.stationCardGradient,
            onPressed: () =>
                Navigator.of(context).pushNamed(SettingsScreen.routeName),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: worldAsync.when(
          data: (world) => progressAsync.when(
            data: (progress) => _buildMapBody(
              context: context,
              world: world,
              progress: progress,
              reduceMotion: reduceMotion,
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => _MapError(ref: ref, error: error),
          ),
          loading: () => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
          error: (error, _) => _MapError(ref: ref, error: error),
        ),
      ),
    );
  }

  Widget _buildMapBody({
    required BuildContext context,
    required World world,
    required ProgressState progress,
    required bool reduceMotion,
  }) {
    if (world.stations.isEmpty) {
      return const _EmptyMapState();
    }

    final game = BioQuestMapGame(
      world: world,
      progress: progress,
      reduceMotion: reduceMotion,
      enableIdleAnimations: widget.enableIdleAnimations,
      onStationTap: (station) => _startQuiz(world, station),
      onStationLongPress: (station) => _openPreview(station),
      onLockedTap: (station) => _showLockedMessage(world, station),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        GameWidget(game: game),
        _MapSemanticsOverlay(
          world: world,
          progress: progress,
          onStationTap: (station) => _startQuiz(world, station),
          onStationLongPress: (station) => _openPreview(station),
          onLockedTap: (station) => _showLockedMessage(world, station),
        ),
      ],
    );
  }

  void _startQuiz(World world, Station station) {
    if (_isNavigating) {
      return;
    }
    _isNavigating = true;
    final session = QuizSession.fromStation(world, station);
    Navigator.of(
      context,
    ).pushNamed(QuizScreen.routeName, arguments: session).whenComplete(() {
      _isNavigating = false;
    });
  }

  void _openPreview(Station station) {
    if (_isNavigating) {
      return;
    }
    _isNavigating = true;
    Navigator.of(context)
        .pushNamed(StationPreviewScreen.routeName, arguments: station.id)
        .whenComplete(() {
          _isNavigating = false;
        });
  }

  void _showLockedMessage(World world, Station station) {
    final message = _lockedMessage(world, station);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _brandIcon(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BioCandyTokens>() ??
        AppTheme.bioCandyTokens;
    const size = 52.0;
    final highlight = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: 0.55),
        Colors.white.withValues(alpha: 0.0),
      ],
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppTheme.unlockedStationGradient,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
          width: 2,
        ),
        boxShadow: [
          ...tokens.buttonShadows,
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: size * 0.12,
              left: size * 0.12,
              child: Container(
                width: size * 0.45,
                height: size * 0.45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: highlight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                'assets/branding/bioquest_quizpath_icon.png',
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.biotech, color: Colors.white, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapSemanticsOverlay extends StatelessWidget {
  const _MapSemanticsOverlay({
    required this.world,
    required this.progress,
    required this.onStationTap,
    required this.onStationLongPress,
    required this.onLockedTap,
  });

  final World world;
  final ProgressState progress;
  final void Function(Station station) onStationTap;
  final void Function(Station station) onStationLongPress;
  final void Function(Station station) onLockedTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Opacity(
        opacity: 0,
        alwaysIncludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final station in world.stations)
              Semantics(
                button: true,
                label: station.title,
                onTap: progress.isStationUnlocked(world, station)
                    ? () => onStationTap(station)
                    : () => onLockedTap(station),
                onLongPress: () => onStationLongPress(station),
                child: const SizedBox(width: 1, height: 1),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapError extends StatelessWidget {
  const _MapError({required this.ref, required this.error});

  final WidgetRef ref;
  final Object error;

  String get _message {
    if (error is FormatException) {
      final message = (error as FormatException).message;
      if (message.isNotEmpty) {
        return message;
      }
    }
    return error.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 52, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              'Unable to load stations.',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please check that the local content is valid and try again.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
            if (_message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _message,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.white60),
              ),
            ],
            const SizedBox(height: 16),
            CandyPillButton(
              onPressed: () {
                ref.invalidate(worldProvider);
                ref.invalidate(progressControllerProvider);
              },
              label: 'Retry',
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMapState extends StatelessWidget {
  const _EmptyMapState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map_outlined, size: 48, color: Colors.white70),
            const SizedBox(height: 12),
            Text(
              'No stations available yet.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Check back soon for the next biology trail.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

String _lockedMessage(World world, Station station) {
  final index = world.stations.indexWhere((entry) => entry.id == station.id);
  if (index <= 0) {
    return 'This station is locked for now.';
  }
  final previous = world.stations[index - 1];
  return 'Pass ${previous.title} (>= ${previous.passPercent.toStringAsFixed(0)}%) to unlock ${station.title}.';
}
