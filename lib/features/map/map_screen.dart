import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/daily_challenge/daily_challenge_screen.dart';
import 'package:bioquest/features/map/learning_materials_screen.dart';
import 'package:bioquest/features/map/world_map_models.dart';
import 'package:bioquest/features/map/widgets/station_preview_sheet.dart';
import 'package:bioquest/features/map/widgets/world_map_canvas.dart';
import 'package:bioquest/features/map/widgets/world_map_header_hud.dart';
import 'package:bioquest/features/map/world_map_theme.dart';
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/features/quiz/domain/quiz_session.dart';
import 'package:bioquest/features/quiz/quiz_screen.dart';
import 'package:bioquest/features/settings/settings_screen.dart';
import 'package:bioquest/features/worlds/world_select_screen.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key, this.enableIdleAnimations = true});

  static const routeName = '/map';
  final bool enableIdleAnimations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final progressAsync = ref.watch(progressControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: worldAsync.when(
        data: (world) => progressAsync.when(
          data: (progress) => WorldMapScreen(
            world: world,
            progress: progress,
            enableIdleAnimations: enableIdleAnimations,
          ),
          loading: () => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
          error: (error, _) => _MapError(ref: ref, error: error),
        ),
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (error, _) => _MapError(ref: ref, error: error),
      ),
    );
  }
}

class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({
    super.key,
    required this.world,
    required this.progress,
    required this.enableIdleAnimations,
  });

  final World world;
  final ProgressState progress;
  final bool enableIdleAnimations;

  @override
  Widget build(BuildContext context) {
    if (world.stations.isEmpty) {
      return Container(
        decoration: const BoxDecoration(gradient: worldMapBackgroundGradient),
        child: const Center(child: _EmptyMapState()),
      );
    }

    final summary = WorldMapProgressSummary.from(
      world: world,
      progress: progress,
    );
    final zones = resolveZoneDefinitions(world);
    final currentIndex = _currentStationIndex(world, progress);
    final currentZone = currentZoneForProgress(world, progress, zones);
    final title = world.title.isNotEmpty ? world.title : 'Biology Quest';
    final subtitle = world.subtitle.isNotEmpty
        ? world.subtitle
        : 'Journey through the Cell Kingdom!';
    final headerHeight = _headerHeight(context);
    final safeTop = MediaQuery.paddingOf(context).top;

    return Container(
      decoration: const BoxDecoration(gradient: worldMapBackgroundGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: _ZoneSpriteBackdrop(
              zones: zones,
              currentZone: currentZone,
              enableIdleAnimations: enableIdleAnimations,
            ),
          ),
          WorldMapCanvas(
            world: world,
            progress: progress,
            zones: zones,
            currentIndex: currentIndex,
            topPadding: headerHeight + 12,
            enableIdleAnimations: enableIdleAnimations,
            onNodeTap: (station, zone) =>
                _showStationPreview(context, station, zone),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: headerHeight,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, safeTop + 8, 16, 12),
                child: WorldMapHeaderHud(
                  title: title,
                  subtitle: subtitle,
                  progressRatio: summary.completionRatio,
                  totalStars: summary.totalStars,
                  maxStars: summary.maxStars,
                  completedCount: summary.completedCount,
                  totalStations: summary.totalStations,
                  currentZoneLabel: currentZone.label,
                  zoneColor: currentZone.color,
                  onOpenWorlds: () => Navigator.of(
                    context,
                  ).pushNamed(WorldSelectScreen.routeName),
                  onOpenDailyChallenge: () => Navigator.of(
                    context,
                  ).pushNamed(DailyChallengeScreen.routeName),
                  onOpenLearningMaterials: () => Navigator.of(
                    context,
                  ).pushNamed(LearningMaterialsScreen.routeName),
                  onOpenSettings: () =>
                      Navigator.of(context).pushNamed(SettingsScreen.routeName),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStationPreview(
    BuildContext context,
    Station station,
    ZoneDefinition zone,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StationPreviewSheet(
        world: world,
        progress: progress,
        station: station,
        zoneLabel: zone.label,
        onStart: () => _startStation(context, station),
      ),
    );
  }

  void _startStation(BuildContext context, Station station) {
    final session = QuizSession.fromStation(
      world,
      station,
      seed: DateTime.now().millisecondsSinceEpoch,
    );
    Navigator.of(context).pushNamed(QuizScreen.routeName, arguments: session);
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
    return Container(
      decoration: const BoxDecoration(gradient: worldMapBackgroundGradient),
      child: Center(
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
      ),
    );
  }
}

class _EmptyMapState extends StatelessWidget {
  const _EmptyMapState();

  @override
  Widget build(BuildContext context) {
    return Padding(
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
    );
  }
}

class _ZoneSpriteBackdrop extends StatefulWidget {
  const _ZoneSpriteBackdrop({
    required this.zones,
    required this.currentZone,
    required this.enableIdleAnimations,
  });

  final List<ZoneDefinition> zones;
  final ZoneDefinition currentZone;
  final bool enableIdleAnimations;

  @override
  State<_ZoneSpriteBackdrop> createState() => _ZoneSpriteBackdropState();
}

class _ZoneSpriteBackdropState extends State<_ZoneSpriteBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (widget.enableIdleAnimations && !_isTestEnvironment()) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _ZoneSpriteBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enableIdleAnimations != oldWidget.enableIdleAnimations) {
      if (widget.enableIdleAnimations && !_isTestEnvironment()) {
        _controller.repeat();
      } else {
        _controller
          ..stop()
          ..value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.zones.isEmpty) {
      return const SizedBox.shrink();
    }

    final sprites = _buildZoneSprites(widget.zones, widget.currentZone);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value * math.pi * 2;
          return Stack(
            fit: StackFit.expand,
            children: [for (final sprite in sprites) _buildSprite(sprite, t)],
          );
        },
      ),
    );
  }

  Widget _buildSprite(_ZoneSprite sprite, double t) {
    final dx = math.sin(t + sprite.phase) * sprite.driftX;
    final dy = math.cos(t + sprite.phase) * sprite.driftY;
    final rotation = sprite.rotation + math.sin(t + sprite.phase) * 0.04;
    return Align(
      alignment: sprite.alignment,
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.rotate(
          angle: rotation,
          child: Opacity(
            opacity: sprite.opacity,
            child: Container(
              width: sprite.size,
              height: sprite.size,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(sprite.size * 0.12),
                border: Border.all(
                  color: sprite.zone.color.withValues(alpha: 0.35),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: sprite.zone.color.withValues(alpha: 0.16),
                    blurRadius: 14,
                    spreadRadius: 0.8,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(sprite.size * 0.12),
                child: Image.asset(
                  sprite.zone.spriteAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isTestEnvironment() {
    var isTest = false;
    assert(() {
      isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
      return true;
    }());
    return isTest;
  }
}

class _ZoneSprite {
  const _ZoneSprite({
    required this.zone,
    required this.alignment,
    required this.size,
    required this.opacity,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.rotation,
  });

  final ZoneDefinition zone;
  final Alignment alignment;
  final double size;
  final double opacity;
  final double driftX;
  final double driftY;
  final double phase;
  final double rotation;
}

const List<Alignment> _kZoneSpriteAlignments = [
  Alignment(-0.85, -0.35),
  Alignment(-0.4, -0.1),
  Alignment(0.2, -0.2),
  Alignment(0.85, 0.1),
  Alignment(0.6, 0.55),
  Alignment(-0.55, 0.8),
  Alignment(-0.2, 1.05),
];

List<_ZoneSprite> _buildZoneSprites(
  List<ZoneDefinition> zones,
  ZoneDefinition currentZone,
) {
  if (zones.isEmpty) {
    return const [];
  }
  return List<_ZoneSprite>.generate(zones.length, (index) {
    final zone = zones[index];
    final isCurrent = zone.label == currentZone.label;
    final baseSize = 120.0 + (index % 2) * 8.0;
    final size = baseSize * (isCurrent ? 1.15 : 1.0);
    final alignment =
        _kZoneSpriteAlignments[index % _kZoneSpriteAlignments.length];
    return _ZoneSprite(
      zone: zone,
      alignment: alignment,
      size: size,
      opacity: 0.65,
      driftX: 4.0 + (index % 2) * 1.4,
      driftY: 4.0 + (index % 3) * 1.2,
      phase: index * 0.9,
      rotation: index.isEven ? -0.08 : 0.08,
    );
  });
}

int _currentStationIndex(World world, ProgressState progress) {
  if (world.stations.isEmpty) {
    return 0;
  }
  for (var i = 0; i < world.stations.length; i += 1) {
    final station = world.stations[i];
    final record = progress.progressFor(world.worldId, station.id);
    final bestPercent = record?.bestPercent ?? 0.0;
    if (bestPercent < station.passPercent) {
      return i;
    }
  }
  return math.max(0, world.stations.length - 1);
}

double _headerHeight(BuildContext context) {
  final safeTop = MediaQuery.paddingOf(context).top;
  final textScale = MediaQuery.textScaleFactorOf(context).clamp(1.0, 1.2);
  return safeTop + 280 + (textScale - 1) * 80;
}
