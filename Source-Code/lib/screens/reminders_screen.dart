import 'package:material_ui/material_ui.dart';

import '../models/care_reminder.dart';
import '../models/pet_content.dart';
import '../theme/app_theme.dart';

enum _ReminderStatusFilter {
  all('All'),
  pending('Pending'),
  completed('Completed');

  const _ReminderStatusFilter(this.label);

  final String label;
}

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({
    super.key,
    required this.pets,
    required this.initialReminders,
    required this.onAddReminder,
    required this.onUpdateReminder,
    required this.onToggleCompleted,
    required this.onRemoveReminder,
  });

  final List<PetProfile> pets;
  final List<CareReminder> initialReminders;
  final Future<List<CareReminder>> Function(CareReminder reminder)
      onAddReminder;
  final Future<List<CareReminder>> Function(CareReminder reminder)
      onUpdateReminder;
  final Future<List<CareReminder>> Function(String reminderId)
      onToggleCompleted;
  final Future<List<CareReminder>> Function(String reminderId) onRemoveReminder;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<CareReminder> _reminders;
  _ReminderStatusFilter _statusFilter = _ReminderStatusFilter.all;
  ReminderCategory? _categoryFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _reminders = List<CareReminder>.from(widget.initialReminders);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _petNameFor(String petId) {
    if (petId.trim().isEmpty) {
      return 'All pets';
    }
    for (final pet in widget.pets) {
      if (pet.id == petId) {
        return pet.name;
      }
    }
    return 'Pet';
  }

  int get _pendingCount => _reminders.where((r) => !r.isCompleted).length;

  int get _completedCount => _reminders.where((r) => r.isCompleted).length;

  int get _overdueCount {
    final now = DateTime.now();
    return _reminders.where((r) => r.isOverdue(now)).length;
  }

  Color _colorForCategory(ReminderCategory category, ColorScheme colors) {
    switch (category) {
      case ReminderCategory.vaccination:
        return AppTheme.secondaryTeal;
      case ReminderCategory.medication:
        return AppTheme.primaryCoral;
      case ReminderCategory.safetyCheck:
        return const Color(0xFF1A5F7A);
      case ReminderCategory.emergencyKit:
        return const Color(0xFF0F766E);
      case ReminderCategory.vetVisit:
        return const Color(0xFF4F46E5);
    }
  }

  IconData _iconForCategory(ReminderCategory category) {
    switch (category) {
      case ReminderCategory.vaccination:
        return Icons.vaccines_rounded;
      case ReminderCategory.medication:
        return Icons.medication_rounded;
      case ReminderCategory.safetyCheck:
        return Icons.shield_outlined;
      case ReminderCategory.emergencyKit:
        return Icons.luggage_outlined;
      case ReminderCategory.vetVisit:
        return Icons.local_hospital_outlined;
    }
  }

  List<CareReminder> get _filteredReminders {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _reminders.where((reminder) {
      if (_statusFilter == _ReminderStatusFilter.pending &&
          reminder.isCompleted) {
        return false;
      }
      if (_statusFilter == _ReminderStatusFilter.completed &&
          !reminder.isCompleted) {
        return false;
      }
      if (_categoryFilter != null && reminder.category != _categoryFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return reminder.title.toLowerCase().contains(query) ||
          reminder.category.label.toLowerCase().contains(query) ||
          reminder.dueDate.toLowerCase().contains(query) ||
          reminder.notes.toLowerCase().contains(query) ||
          _petNameFor(reminder.petId).toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.dueDate.compareTo(b.dueDate);
    });
    return filtered;
  }

  Future<void> _toggleCompleted(CareReminder reminder) async {
    final updated = await widget.onToggleCompleted(reminder.id);
    if (!mounted) {
      return;
    }
    setState(() => _reminders = List<CareReminder>.from(updated));
  }

  Future<void> _openForm({CareReminder? existing}) async {
    final saved = await showModalBottomSheet<CareReminder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReminderFormSheet(
        pets: widget.pets,
        existing: existing,
      ),
    );
    if (saved == null || !mounted) {
      return;
    }

    final updated = existing == null
        ? await widget.onAddReminder(saved)
        : await widget.onUpdateReminder(saved);
    if (!mounted) {
      return;
    }
    setState(() => _reminders = List<CareReminder>.from(updated));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Added reminder "${saved.title}".'
                : 'Updated reminder "${saved.title}".',
          ),
        ),
      );
  }

  Future<void> _confirmDelete(CareReminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
            size: 30,
          ),
          title: const Text('Delete reminder?'),
          content: Text('Remove "${reminder.title}" from your reminders list?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_delete_reminder_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final updated = await widget.onRemoveReminder(reminder.id);
    if (!mounted) {
      return;
    }
    setState(() => _reminders = List<CareReminder>.from(updated));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Deleted "${reminder.title}".')),
      );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = _ReminderStatusFilter.all;
      _categoryFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    final filtered = _filteredReminders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vaccination & Safety Reminders'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_reminder_button'),
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_alert_rounded),
        label: const Text('Add reminder'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('reminders_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryCoral, Color(0xFFC8553D)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CARE & SAFETY SCHEDULE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$_pendingCount active reminder${_pendingCount == 1 ? '' : 's'}',
                    key: const Key('reminders_summary_headline'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _ReminderStat(label: 'Pending', value: '$_pendingCount'),
                      _ReminderStat(label: 'Overdue', value: '$_overdueCount'),
                      _ReminderStat(label: 'Done', value: '$_completedCount'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('reminder_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search vaccine, safety check, or pet',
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
              children: _ReminderStatusFilter.values.map((status) {
                return ChoiceChip(
                  key: Key('reminder_status_${status.name}'),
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
                    key: const Key('reminder_category_all'),
                    label: const Text('All types'),
                    selected: _categoryFilter == null,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                  ...ReminderCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        key: Key('reminder_category_${category.name}'),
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
            if (filtered.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 36,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No matching reminders',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map((reminder) {
                final overdue = reminder.isOverdue(now);
                final accent = overdue
                    ? colors.error
                    : _colorForCategory(reminder.category, colors);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('reminder_card_${reminder.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      side: overdue
                          ? BorderSide(color: colors.error, width: 1.4)
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      onTap: () => _openForm(existing: reminder),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              key: Key('reminder_checkbox_${reminder.id}'),
                              value: reminder.isCompleted,
                              onChanged: (_) => _toggleCompleted(reminder),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    reminder.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      decoration: reminder.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: reminder.isCompleted
                                          ? colors.onSurfaceVariant
                                          : colors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _ReminderPill(
                                        icon: _iconForCategory(
                                          reminder.category,
                                        ),
                                        label: reminder.category.label,
                                        color: accent,
                                      ),
                                      _ReminderPill(
                                        label: overdue
                                            ? 'Overdue • ${reminder.dueDate}'
                                            : reminder.dueDate,
                                        color: overdue
                                            ? colors.error
                                            : AppTheme.secondaryTeal,
                                      ),
                                      _ReminderPill(
                                        label: _petNameFor(reminder.petId),
                                        color: colors.primary,
                                      ),
                                      _ReminderPill(
                                        label: reminder.frequency.label,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                  if (reminder.notes.trim().isNotEmpty) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      reminder.notes.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              key: Key('delete_reminder_${reminder.id}'),
                              tooltip: 'Delete reminder',
                              onPressed: () => _confirmDelete(reminder),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colors.onSurfaceVariant,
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

class _ReminderStat extends StatelessWidget {
  const _ReminderStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.90),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderPill extends StatelessWidget {
  const _ReminderPill({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderFormSheet extends StatefulWidget {
  const _ReminderFormSheet({
    required this.pets,
    this.existing,
  });

  final List<PetProfile> pets;
  final CareReminder? existing;

  @override
  State<_ReminderFormSheet> createState() => _ReminderFormSheetState();
}

class _ReminderFormSheetState extends State<_ReminderFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _dueDateController;
  late final TextEditingController _notesController;

  late ReminderCategory _category;
  late ReminderFrequency _frequency;
  late String _selectedPetId;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _dueDateController = TextEditingController(
      text: existing?.dueDate ?? _formatDate(DateTime.now().add(const Duration(days: 7))),
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _category = existing?.category ?? ReminderCategory.vaccination;
    _frequency = existing?.frequency ?? ReminderFrequency.once;
    _selectedPetId = existing?.petId ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dueDateController.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      _dueDateController.text = _formatDate(picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final existing = widget.existing;
    final reminder = CareReminder(
      id: existing?.id ?? 'rem_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      dueDate: _dueDateController.text.trim(),
      petId: _selectedPetId,
      frequency: _frequency,
      notes: _notesController.text.trim(),
      isCompleted: existing?.isCompleted ?? false,
      isCustom: true,
    );
    Navigator.of(context).pop(reminder);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.existing != null;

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
                isEditing ? 'Edit reminder' : 'Add reminder',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('reminder_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter a reminder title.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'DHPP Booster Vaccination',
                  prefixIcon: Icon(Icons.notifications_active_outlined),
                ),
              ),
              const SizedBox(height: 12),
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
                children: ReminderCategory.values.map((category) {
                  return ChoiceChip(
                    key: Key('reminder_form_cat_${category.name}'),
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('reminder_due_date_field'),
                controller: _dueDateController,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter a due date.'
                    : null,
                decoration: InputDecoration(
                  labelText: 'Due date (YYYY-MM-DD) *',
                  hintText: '2027-01-15',
                  prefixIcon: const Icon(Icons.event_outlined),
                  suffixIcon: IconButton(
                    tooltip: 'Pick date',
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Repeat',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ReminderFrequency.values.map((freq) {
                  return ChoiceChip(
                    key: Key('reminder_form_freq_${freq.name}'),
                    label: Text(freq.label),
                    selected: _frequency == freq,
                    onSelected: (_) => setState(() => _frequency = freq),
                  );
                }).toList(),
              ),
              if (widget.pets.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Pet',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('All pets'),
                      selected: _selectedPetId.isEmpty,
                      onSelected: (_) => setState(() => _selectedPetId = ''),
                    ),
                    ...widget.pets.map(
                      (pet) => ChoiceChip(
                        label: Text(pet.name),
                        selected: _selectedPetId == pet.id,
                        onSelected: (_) =>
                            setState(() => _selectedPetId = pet.id),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('reminder_notes_field'),
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Bring vaccine booklet and carrier',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('save_reminder_button'),
                onPressed: _save,
                child: Text(isEditing ? 'Update reminder' : 'Save reminder'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
