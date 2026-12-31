import 'package:material_ui/material_ui.dart';

import '../models/preparation_progress.dart';
import '../theme/app_theme.dart';

class PreparationProgressScreen extends StatelessWidget {
  const PreparationProgressScreen({
    super.key,
    required this.snapshot,
    required this.onNavigatePillar,
    this.ownerName = '',
  });

  final PreparationProgressSnapshot snapshot;
  final ValueChanged<String> onNavigatePillar;
  final String ownerName;

  IconData _iconForPillar(String id) {
    switch (id) {
      case 'checklist':
        return Icons.checklist_rounded;
      case 'evacuation':
        return Icons.directions_run_rounded;
      case 'pets':
        return Icons.pets_rounded;
      case 'network':
        return Icons.contact_phone_rounded;
      case 'medical':
        return Icons.medical_information_rounded;
      case 'alerts':
        return Icons.warning_amber_rounded;
      case 'learning':
        return Icons.school_rounded;
      default:
        return Icons.verified_user_outlined;
    }
  }

  Color _colorForPillar(String id, ColorScheme colors) {
    switch (id) {
      case 'checklist':
        return AppTheme.secondaryTeal;
      case 'evacuation':
        return AppTheme.primaryCoral;
      case 'pets':
        return const Color(0xFFB45309);
      case 'network':
        return const Color(0xFF1A5F7A);
      case 'medical':
        return const Color(0xFF0F766E);
      case 'alerts':
        return colors.error;
      case 'learning':
        return const Color(0xFF4F46E5);
      default:
        return colors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final percent = snapshot.overallPercent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparation Progress'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('preparation_progress_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.secondaryTeal, Color(0xFF114B4A)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'READINESS SCORE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(999)),
                        ),
                        child: Text(
                          snapshot.tier.label,
                          key: const Key('progress_tier_badge'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$percent%',
                        key: const Key('progress_overall_percent'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            ownerName.trim().isNotEmpty
                                ? 'Overall readiness for $ownerName\'s household'
                                : 'Overall household emergency readiness',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.90),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    child: LinearProgressIndicator(
                      value: snapshot.overallProgress,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.24),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${snapshot.completedPillarsCount} of ${snapshot.totalPillarsCount} readiness pillars completed',
                    key: const Key('progress_completed_pillars_text'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (snapshot.nextActions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Recommended Next Steps',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...snapshot.nextActions.map((pillar) {
                final accent = _colorForPillar(pillar.id, colors);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    key: Key('next_step_${pillar.id}'),
                    color: accent.withValues(alpha: 0.08),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onNavigatePillar(pillar.id),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              _iconForPillar(pillar.id),
                              color: accent,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pillar.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    pillar.subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${pillar.percent}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: accent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
            Text(
              'All Readiness Pillars',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...snapshot.pillars.map((pillar) {
              final accent = pillar.isComplete
                  ? AppTheme.secondaryTeal
                  : _colorForPillar(pillar.id, colors);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  key: Key('pillar_card_${pillar.id}'),
                  color: colors.surfaceContainerLow,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onNavigatePillar(pillar.id),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                ),
                                child: Icon(
                                  pillar.isComplete
                                      ? Icons.check_circle_rounded
                                      : _iconForPillar(pillar.id),
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pillar.title,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      pillar.subtitle,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${pillar.percent}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(999)),
                            child: LinearProgressIndicator(
                              value: pillar.progress,
                              minHeight: 7,
                              backgroundColor: colors.surfaceContainerHighest,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(accent),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              pillar.isComplete
                                  ? 'Completed • Review'
                                  : pillar.actionLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
