import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';

class StationNode extends StatelessWidget {
  const StationNode({
    super.key,
    required this.station,
    required this.unlocked,
    required this.onTap,
  });

  final Station station;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = unlocked
        ? colorScheme.primaryContainer
        : colorScheme.surfaceVariant;
    final borderColor = unlocked
        ? colorScheme.primary
        : colorScheme.onSurface.withOpacity(0.4);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 260,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: unlocked
                ? [
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    station.isBoss ? Icons.shield : Icons.location_on,
                    color: unlocked ? colorScheme.primary : borderColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      station.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: unlocked
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${station.questions.length} questions',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Pass ${station.passPercent.toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (station.isCheckpoint)
                    _Badge(
                      label: 'Checkpoint',
                      color: unlocked ? colorScheme.primary : borderColor,
                    ),
                  if (station.isBoss)
                    _Badge(
                      label: 'Boss',
                      color: unlocked ? colorScheme.error : borderColor,
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      unlocked ? 'Unlocked' : 'Locked',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: unlocked
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
