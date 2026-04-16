import 'package:flutter/material.dart';

import '../../domain/entities/navigation_instruction.dart';

/// Google-Maps-style banner stacked over the map region.
class DirectionOverlayBanner extends StatelessWidget {
  const DirectionOverlayBanner({super.key, required this.instruction});

  final NavigationInstruction instruction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final distance = instruction.distanceMeters;

    return Semantics(
      container: true,
      liveRegion: true,
      label: _semanticsLabel(instruction, distance),
      child: Material(
        elevation: 6,
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                excludeSemantics: true,
                child: Icon(
                  Icons.navigation_rounded,
                  size: 28,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      instruction.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(instruction.detail, style: theme.textTheme.bodyMedium),
                    if (distance != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'In about $distance meters',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _semanticsLabel(NavigationInstruction i, int? meters) {
  final buffer = StringBuffer('Navigation. ${i.title}. ${i.detail}');
  if (meters != null) buffer.write(' In about $meters meters.');
  return buffer.toString();
}
