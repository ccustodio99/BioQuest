import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/map/world_map_theme.dart';
import 'package:bioquest/shared/ui/bio_candy_panel.dart';
import 'package:bioquest/shared/widgets/background_scrim.dart';

class LearningMaterialViewerScreen extends StatefulWidget {
  const LearningMaterialViewerScreen({super.key, required this.material});

  final LearningMaterial material;

  @override
  State<LearningMaterialViewerScreen> createState() =>
      _LearningMaterialViewerScreenState();
}

class _LearningMaterialViewerScreenState
    extends State<LearningMaterialViewerScreen> {
  late final PdfControllerPinch _controller;

  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(
      document: PdfDocument.openAsset(widget.material.assetPath),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.material.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BackgroundScrim(
        gradient: worldMapBackgroundGradient,
        backgroundOpacity: 0.0,
        scrimOpacity: 0.42,
        vignetteOpacity: 0.5,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: BioCandyPanel(
              padding: const EdgeInsets.all(8),
              child: Stack(
                children: [
                  PdfViewPinch(
                    controller: _controller,
                    builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
                      options: const DefaultBuilderOptions(),
                      documentLoaderBuilder: (_) => const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                      pageLoaderBuilder: (_) => const Center(
                        child: CircularProgressIndicator(color: Colors.white54),
                      ),
                      errorBuilder: (context, error) =>
                          _PdfErrorState(message: error.toString()),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: _PageIndicator(controller: _controller),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.controller});

  final PdfControllerPinch controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: controller.pageListenable,
      builder: (context, page, child) {
        final total = controller.pagesCount;
        if (total == null || total == 0) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: Text(
            'Page $page of $total',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}

class _PdfErrorState extends StatelessWidget {
  const _PdfErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final displayMessage = message.isEmpty
        ? 'Unable to load this PDF.'
        : 'Unable to load this PDF. $message';
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          displayMessage,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ),
    );
  }
}
