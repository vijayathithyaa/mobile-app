import 'package:flutter/material.dart';

/// Top hero banner framing why workplace etiquette mistakes matter for freshers.
class HeroEtiquetteBanner extends StatelessWidget {
  const HeroEtiquetteBanner({
    super.key,
    required this.totalMistakes,
    required this.savedCount,
    required this.onExploreGuides,
    required this.onStartSelfCheck,
  });

  final int totalMistakes;
  final int savedCount;
  final VoidCallback onExploreGuides;
  final VoidCallback onStartSelfCheck;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            const Color(0xFF1F385E),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'COMMON MISTAKES',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$savedCount/$totalMistakes saved',
                style: textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "Most early-career slips aren't technical.",
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Spot subtle etiquette mistakes in meetings, chat, email, and feedback before they cost you trust.',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onExploreGuides,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colorScheme.primary,
                ),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Situation Guides'),
              ),
              OutlinedButton.icon(
                onPressed: onStartSelfCheck,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
                icon: const Icon(Icons.checklist_outlined, size: 18),
                label: const Text('Self-Check'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
