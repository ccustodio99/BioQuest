import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/presentation/content_providers.dart';
import 'package:bioquest/features/map/learning_materials/learning_material_opener.dart';
import 'package:bioquest/features/map/learning_material_viewer_screen.dart';
import 'package:bioquest/features/map/world_map_models.dart';
import 'package:bioquest/features/map/world_map_theme.dart';
import 'package:bioquest/features/map/widgets/world_map_header_hud.dart'
    show WorldMapProgressBar, WorldMapStatCard;
import 'package:bioquest/features/progress/application/progress_controller.dart';
import 'package:bioquest/features/progress/domain/progress.dart';
import 'package:bioquest/shared/theme/app_theme.dart';
import 'package:bioquest/shared/ui/bio_badge.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/ui/candy_icon_button.dart';
import 'package:bioquest/shared/ui/candy_pill_button.dart';
import 'package:bioquest/shared/widgets/background_scrim.dart';
import 'package:bioquest/shared/widgets/candy_background.dart'
    show PositionedCandySpark, PositionedGlowingOrb;
import 'package:bioquest/shared/widgets/candy_chip.dart';

class LearningMaterialsScreen extends ConsumerWidget {
  const LearningMaterialsScreen({super.key});

  static const routeName = '/learning_materials';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worldAsync = ref.watch(worldProvider);
    final materialsAsync = ref.watch(learningMaterialsProvider);
    final progress =
        ref.watch(progressControllerProvider).asData?.value ??
        ProgressState.empty;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: BackgroundScrim(
        gradient: worldMapBackgroundGradient,
        backgroundOpacity: 0.0,
        scrimOpacity: 0.42,
        vignetteOpacity: 0.52,
        decorations: const _LearningMaterialsDecorations(),
        child: SafeArea(
          child: worldAsync.when(
            data: (world) => materialsAsync.when(
              data: (materials) {
                final filtered = materials
                    .where((material) => material.appliesTo(world.worldId))
                    .toList(growable: false);
                final summary = WorldMapProgressSummary.from(
                  world: world,
                  progress: progress,
                );
                final zones = resolveZoneDefinitions(world);
                final currentZone = currentZoneForProgress(
                  world,
                  progress,
                  zones,
                );
                return _LearningMaterialsContent(
                  world: world,
                  materials: filtered,
                  summary: summary,
                  currentZone: currentZone,
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (error, _) => _LearningMaterialsError(
                message: 'Unable to load learning materials: $error',
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => _LearningMaterialsError(
              message: 'Unable to load world: $error',
            ),
          ),
        ),
      ),
    );
  }
}

class _LearningMaterialsContent extends StatelessWidget {
  const _LearningMaterialsContent({
    required this.world,
    required this.materials,
    required this.summary,
    required this.currentZone,
  });

  final World world;
  final List<LearningMaterial> materials;
  final WorldMapProgressSummary summary;
  final ZoneDefinition currentZone;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          sliver: SliverToBoxAdapter(
            child: _LearningMaterialsHeader(
              world: world,
              summary: summary,
              currentZone: currentZone,
              materialCount: materials.length,
            ),
          ),
        ),
        if (materials.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Center(
                child: Text(
                  'No learning materials available for ${world.title}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final material = materials[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 0, right: 0, bottom: 12),
                  child: _LearningMaterialCard(material: material),
                );
              }, childCount: materials.length),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _LearningMaterialsHeader extends StatelessWidget {
  const _LearningMaterialsHeader({
    required this.world,
    required this.summary,
    required this.currentZone,
    required this.materialCount,
  });

  final World world;
  final WorldMapProgressSummary summary;
  final ZoneDefinition currentZone;
  final int materialCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BioCandyPanel(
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
                      'Learning Materials',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      world.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      world.subtitle,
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
                label: 'Materials',
                value: '$materialCount',
                icon: Icons.menu_book,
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
                helper: '${summary.totalStars}/${summary.maxStars}',
                accent: const Color(0xFFFFD770),
                asset: 'assets/sprites/unit_metabolism/atp_token_gem.png',
              ),
              const SizedBox(width: 12),
              WorldMapStatCard(
                size: 72,
                label: 'Stations',
                value: summary.completedCount.toString(),
                helper: '${summary.completedCount}/${summary.totalStations}',
                accent: const Color(0xFF7CF3D8),
                asset:
                    'assets/sprites/unit_cells/cell_icon_generic_cross_section.png',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LearningMaterialsError extends StatelessWidget {
  const _LearningMaterialsError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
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

class _LearningMaterialsDecorations extends StatelessWidget {
  const _LearningMaterialsDecorations();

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

class _LearningMaterialCard extends StatelessWidget {
  const _LearningMaterialCard({required this.material});

  final LearningMaterial material;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fileTypeLabel = material.fileType.toUpperCase();
    final worldLabel = material.worldIds.isEmpty
        ? 'All Worlds'
        : material.worldIds.join(', ');

    return BioCandyPanel(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    material.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                BioBadge(
                  label: 'Type',
                  value: fileTypeLabel,
                  icon: _iconForExtension(material.fileType),
                  gradient: AppTheme.worldInfoGradient,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              material.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            CandyChip(
              label: worldLabel,
              icon: Icons.map_outlined,
              gradient: AppTheme.unlockedStationGradient,
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: CandyPillButton(
                label: 'Open',
                icon: Icons.open_in_new,
                gradient: AppTheme.primaryCtaGradient,
                onPressed: () => _handleOpen(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleOpen(BuildContext context) async {
    if (_isPdf(material.fileType)) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LearningMaterialViewerScreen(material: material),
        ),
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      await openLearningMaterial(material);
    } on UnsupportedError catch (error) {
      _showMessage(
        messenger,
        error.message ??
            'Opening learning materials is not supported on this platform.',
      );
    } catch (error) {
      _showMessage(messenger, _formatOpenError(error));
    }
  }

  void _showMessage(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatOpenError(Object error) {
    final raw = error.toString();
    const prefix = 'Exception: ';
    final message = raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
    final normalized = message.toLowerCase();
    if (normalized.contains('no app found')) {
      return 'No app installed to open this file.';
    }
    if (normalized.contains('opened incorrectly')) {
      return 'Unable to open this file with installed apps.';
    }
    return message.isEmpty ? 'Unable to open "${material.title}".' : message;
  }
}

IconData _iconForExtension(String type) {
  switch (type.toLowerCase()) {
    case 'pdf':
      return Icons.picture_as_pdf;
    case 'doc':
    case 'docx':
      return Icons.description;
    case 'ppt':
    case 'pptx':
      return Icons.slideshow;
    default:
      return Icons.insert_drive_file;
  }
}

bool _isPdf(String type) => type.toLowerCase() == 'pdf';
