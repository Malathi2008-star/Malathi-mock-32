import 'package:material_ui/material_ui.dart';

import '../models/pet_content.dart';
import '../theme/app_theme.dart';

class EmergencyPrepChecklistScreen extends StatefulWidget {
  const EmergencyPrepChecklistScreen({
    super.key,
    required this.initialCompletedIds,
    required this.onToggleItem,
  });

  final Set<String> initialCompletedIds;
  final Future<Set<String>> Function(String itemId) onToggleItem;

  @override
  State<EmergencyPrepChecklistScreen> createState() =>
      _EmergencyPrepChecklistScreenState();
}

class _EmergencyPrepChecklistScreenState
    extends State<EmergencyPrepChecklistScreen> {
  late Set<String> _completedIds;
  GuideCategory? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _completedIds = Set<String>.from(widget.initialCompletedIds);
  }

  Future<void> _toggle(String itemId) async {
    final updated = await widget.onToggleItem(itemId);
    if (!mounted) {
      return;
    }
    setState(() => _completedIds = Set<String>.from(updated));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final allItems = PetReadyContent.readinessChecklist;
    final completedCount = allItems
        .where((item) => _completedIds.contains(item.id))
        .length;
    final progress =
        allItems.isEmpty ? 0.0 : completedCount / allItems.length;

    final filteredItems = _categoryFilter == null
        ? allItems
        : allItems
            .where((item) => item.category == _categoryFilter)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparation Checklist'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.secondaryTeal, Color(0xFF154E4D)],
                ),
                borderRadius: const BorderRadius.all(Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HOUSEHOLD READINESS',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$completedCount of ${allItems.length} prep items ready',
                    key: const Key('checklist_progress_label'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    completedCount == allItems.length
                        ? 'All set! Review your emergency kit every 3 months.'
                        : 'Check off each item as you pack or prepare it.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _categoryFilter == null,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                  ...GuideCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(category.label),
                        selected: _categoryFilter == category,
                        onSelected: (_) => setState(
                          () => _categoryFilter =
                              _categoryFilter == category ? null : category,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...filteredItems.map((item) {
              final done = _completedIds.contains(item.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: colors.surfaceContainerLow,
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    key: Key('prep_checkbox_${item.id}'),
                    value: done,
                    onChanged: (_) => _toggle(item.id),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(item.detail),
                        const SizedBox(height: 4),
                        Text(
                          item.category.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.secondaryTeal,
                          ),
                        ),
                      ],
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
