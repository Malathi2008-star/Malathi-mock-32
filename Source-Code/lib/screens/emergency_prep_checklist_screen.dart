import 'package:material_ui/material_ui.dart';

import '../models/pet_content.dart';
import '../theme/app_theme.dart';

enum _ChecklistStatusFilter {
  all('All'),
  remaining('Remaining'),
  ready('Ready');

  const _ChecklistStatusFilter(this.label);

  final String label;
}

class EmergencyPrepChecklistScreen extends StatefulWidget {
  const EmergencyPrepChecklistScreen({
    super.key,
    required this.initialCompletedIds,
    required this.onToggleItem,
    this.initialCustomItems = const <PrepChecklistItem>[],
    this.onAddCustomItem,
    this.onRemoveCustomItem,
    this.onSetAllCompleted,
  });

  final Set<String> initialCompletedIds;
  final Future<Set<String>> Function(String itemId) onToggleItem;
  final List<PrepChecklistItem> initialCustomItems;
  final Future<List<PrepChecklistItem>> Function(PrepChecklistItem item)?
      onAddCustomItem;
  final Future<List<PrepChecklistItem>> Function(String itemId)?
      onRemoveCustomItem;
  final Future<Set<String>> Function(Set<String> itemIds)? onSetAllCompleted;

  @override
  State<EmergencyPrepChecklistScreen> createState() =>
      _EmergencyPrepChecklistScreenState();
}

class _EmergencyPrepChecklistScreenState
    extends State<EmergencyPrepChecklistScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _completedIds;
  late List<PrepChecklistItem> _customItems;
  GuideCategory? _categoryFilter;
  _ChecklistStatusFilter _statusFilter = _ChecklistStatusFilter.all;
  String _searchQuery = '';

  List<PrepChecklistItem> get _allItems => <PrepChecklistItem>[
        ..._customItems,
        ...PetReadyContent.readinessChecklist,
      ];

  @override
  void initState() {
    super.initState();
    _completedIds = Set<String>.from(widget.initialCompletedIds);
    _customItems = List<PrepChecklistItem>.from(widget.initialCustomItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggle(String itemId) async {
    final updated = await widget.onToggleItem(itemId);
    if (!mounted) {
      return;
    }
    setState(() => _completedIds = Set<String>.from(updated));
  }

  Future<void> _markAllReady() async {
    final allIds = _allItems.map((item) => item.id).toSet();
    if (widget.onSetAllCompleted != null) {
      final updated = await widget.onSetAllCompleted!(allIds);
      if (!mounted) {
        return;
      }
      setState(() => _completedIds = Set<String>.from(updated));
    } else {
      setState(() => _completedIds = allIds);
    }
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('All checklist items marked ready!')),
      );
  }

  Future<void> _confirmResetAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          icon: Icon(
            Icons.restart_alt_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
            size: 30,
          ),
          title: const Text('Reset checklist?'),
          content: const Text(
            'This will uncheck all ready items so you can start a fresh safety review.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_reset_checklist_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    if (widget.onSetAllCompleted != null) {
      final updated = await widget.onSetAllCompleted!(<String>{});
      if (!mounted) {
        return;
      }
      setState(() => _completedIds = Set<String>.from(updated));
    } else {
      setState(() => _completedIds = <String>{});
    }
  }

  Future<void> _openAddItemSheet() async {
    final created = await showModalBottomSheet<PrepChecklistItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddChecklistItemSheet(),
    );
    if (created == null || !mounted) {
      return;
    }

    if (widget.onAddCustomItem != null) {
      final updated = await widget.onAddCustomItem!(created);
      if (!mounted) {
        return;
      }
      setState(() => _customItems = List<PrepChecklistItem>.from(updated));
    } else {
      setState(() => _customItems = <PrepChecklistItem>[created, ..._customItems]);
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added "${created.title}" to your checklist.')),
      );
  }

  Future<void> _removeCustomItem(PrepChecklistItem item) async {
    if (widget.onRemoveCustomItem != null) {
      final updated = await widget.onRemoveCustomItem!(item.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _customItems = List<PrepChecklistItem>.from(updated);
        _completedIds.remove(item.id);
      });
    } else {
      setState(() {
        _customItems.removeWhere((entry) => entry.id == item.id);
        _completedIds.remove(item.id);
      });
    }

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${item.title}".'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              if (widget.onAddCustomItem != null) {
                final restored = await widget.onAddCustomItem!(item);
                if (!mounted) {
                  return;
                }
                setState(
                  () => _customItems = List<PrepChecklistItem>.from(restored),
                );
              } else {
                setState(
                  () => _customItems = <PrepChecklistItem>[item, ..._customItems],
                );
              }
            },
          ),
        ),
      );
  }

  List<PrepChecklistItem> get _filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _allItems.where((item) {
      if (_categoryFilter != null && item.category != _categoryFilter) {
        return false;
      }
      final done = _completedIds.contains(item.id);
      if (_statusFilter == _ChecklistStatusFilter.remaining && done) {
        return false;
      }
      if (_statusFilter == _ChecklistStatusFilter.ready && !done) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.title.toLowerCase().contains(query) ||
          item.detail.toLowerCase().contains(query) ||
          item.category.label.toLowerCase().contains(query);
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _categoryFilter = null;
      _statusFilter = _ChecklistStatusFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final allItems = _allItems;
    final completedCount = allItems
        .where((item) => _completedIds.contains(item.id))
        .length;
    final progress =
        allItems.isEmpty ? 0.0 : completedCount / allItems.length;
    final percent = (progress * 100).round();
    final filteredItems = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparation Checklist'),
        actions: [
          PopupMenuButton<String>(
            key: const Key('checklist_menu_button'),
            tooltip: 'Checklist actions',
            onSelected: (value) {
              if (value == 'mark_all') {
                _markAllReady();
              } else if (value == 'reset') {
                _confirmResetAll();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem<String>(
                value: 'mark_all',
                child: Row(
                  children: [
                    Icon(Icons.done_all_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Mark all ready'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Reset checklist'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_prep_item_button'),
        onPressed: _openAddItemSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add item'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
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
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'HOUSEHOLD READINESS',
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
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(999)),
                        ),
                        child: Text(
                          '$percent%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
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
                        : 'Check off items as you pack, or add custom reminders.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('checklist_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search checklist items',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _ChecklistStatusFilter.values.map((status) {
                return ChoiceChip(
                  key: Key('checklist_status_${status.name}'),
                  label: Text(status.label),
                  selected: _statusFilter == status,
                  onSelected: (_) => setState(() => _statusFilter = status),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All categories'),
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
            if (filteredItems.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.checklist_rtl_rounded,
                        size: 36,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _statusFilter == _ChecklistStatusFilter.remaining &&
                                _searchQuery.isEmpty &&
                                _categoryFilter == null
                            ? 'Everything is ready!'
                            : 'No matching checklist items',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        key: const Key('clear_checklist_filters_button'),
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Show all items'),
                      ),
                    ],
                  ),
                ),
              )
            else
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
                      secondary: item.isCustom
                          ? IconButton(
                              key: Key('delete_custom_prep_${item.id}'),
                              tooltip: 'Remove ${item.title}',
                              onPressed: () => _removeCustomItem(item),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colors.onSurfaceVariant,
                              ),
                            )
                          : null,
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
                          if (item.detail.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(item.detail),
                          ],
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            children: [
                              Text(
                                item.category.label,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.secondaryTeal,
                                ),
                              ),
                              if (item.isCustom)
                                const Text(
                                  '• Custom',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryCoral,
                                  ),
                                ),
                            ],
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

class _AddChecklistItemSheet extends StatefulWidget {
  const _AddChecklistItemSheet();

  @override
  State<_AddChecklistItemSheet> createState() => _AddChecklistItemSheetState();
}

class _AddChecklistItemSheetState extends State<_AddChecklistItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _detailController = TextEditingController();
  GuideCategory _category = GuideCategory.emergencyKit;

  @override
  void dispose() {
    _titleController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final item = PrepChecklistItem(
      id: 'custom_prep_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      detail: _detailController.text.trim(),
      category: _category,
      isCustom: true,
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add checklist item',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('custom_prep_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an item title.';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Item title *',
                  hintText: 'Spare pet boots',
                  prefixIcon: Icon(Icons.add_task_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('custom_prep_detail_field'),
                controller: _detailController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes or detail (optional)',
                  hintText: 'Protects paws on hot pavement or debris',
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Category',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: GuideCategory.values.map((category) {
                  return ChoiceChip(
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const Key('save_custom_prep_button'),
                onPressed: _save,
                child: const Text('Add to checklist'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
