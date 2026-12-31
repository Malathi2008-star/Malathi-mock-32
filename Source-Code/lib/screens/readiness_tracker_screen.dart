import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/readiness_tracker.dart';

enum _TrackerFilter {
  all('All'),
  inProgress('In progress'),
  completed('Completed');

  const _TrackerFilter(this.label);

  final String label;
}

class ReadinessTrackerScreen extends StatefulWidget {
  const ReadinessTrackerScreen({
    super.key,
    required this.snapshot,
    required this.onOpenCategory,
  });

  final ReadinessSnapshot snapshot;
  final ValueChanged<String> onOpenCategory;

  @override
  State<ReadinessTrackerScreen> createState() => _ReadinessTrackerScreenState();
}

class _ReadinessTrackerScreenState extends State<ReadinessTrackerScreen> {
  _TrackerFilter _filter = _TrackerFilter.all;

  IconData _iconForCategory(String id) {
    switch (id) {
      case 'pets':
        return Icons.pets_rounded;
      case 'checklist':
        return Icons.checklist_rounded;
      case 'evac':
        return Icons.directions_run_rounded;
      case 'vet':
        return Icons.local_hospital_rounded;
      case 'shelter':
        return Icons.home_work_rounded;
      case 'contacts':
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

  List<ReadinessCategory> get _filteredCategories {
    switch (_filter) {
      case _TrackerFilter.all:
        return widget.snapshot.categories;
      case _TrackerFilter.inProgress:
        return widget.snapshot.categories
            .where((category) => !category.isComplete)
            .toList();
      case _TrackerFilter.completed:
        return widget.snapshot.categories
            .where((category) => category.isComplete)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final snapshot = widget.snapshot;
    final filtered = _filteredCategories;
    final nextActions = snapshot.nextActions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparation Progress'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('readiness_tracker_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.secondaryTeal, Color(0xFF154E4D)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: 1.0,
                          strokeWidth: 8,
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                        CircularProgressIndicator(
                          value: snapshot.overallProgress,
                          strokeWidth: 8,
                          color: Colors.white,
                          strokeCap: StrokeCap.round,
                        ),
                        Text(
                          '${snapshot.overallPercent}%',
                          key: const Key('tracker_overall_percent'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'READINESS SCORE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          snapshot.statusLabel,
                          key: const Key('tracker_status_label'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${snapshot.completedCategoriesCount} of ${snapshot.categories.length} areas complete',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.90),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (nextActions.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Recommended Next Steps',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: AppTheme.primaryCoral.withValues(alpha: 0.10),
                child: Column(
                  children: nextActions.asMap().entries.map((entry) {
                    final index = entry.key;
                    final action = entry.value;
                    return Column(
                      children: [
                        if (index > 0)
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ListTile(
                          leading: Icon(
                            _iconForCategory(action.id),
                            color: AppTheme.primaryCoral,
                          ),
                          title: Text(
                            action.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            action.subtitle,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                          ),
                          onTap: () => widget.onOpenCategory(action.id),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _TrackerFilter.values.map((filter) {
                return ChoiceChip(
                  key: Key('tracker_filter_${filter.name}'),
                  label: Text(filter.label),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 36,
                        color: AppTheme.secondaryTeal,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _filter == _TrackerFilter.inProgress
                            ? 'All areas are complete!'
                            : 'No completed areas yet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () =>
                            setState(() => _filter = _TrackerFilter.all),
                        child: const Text('Show all areas'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map((category) {
                final accent = category.isComplete
                    ? AppTheme.secondaryTeal
                    : AppTheme.primaryCoral;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('tracker_card_${category.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onOpenCategory(category.id),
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
                                    category.isComplete
                                        ? Icons.check_circle_rounded
                                        : _iconForCategory(category.id),
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        category.subtitle,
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
                                  '${category.completed}/${category.total}',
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
                                value: category.progress,
                                minHeight: 6,
                                backgroundColor: colors.surfaceContainerHighest,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(accent),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  '${category.percent}% complete',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  category.actionLabel,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: accent,
                                ),
                              ],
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
