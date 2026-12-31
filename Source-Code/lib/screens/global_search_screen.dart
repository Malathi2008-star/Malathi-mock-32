import 'package:material_ui/material_ui.dart';

import '../models/care_reminder.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_shelter.dart';
import '../models/medical_record.dart';
import '../models/pet_content.dart';
import '../models/vet_hospital.dart';
import '../theme/app_theme.dart';
import '../utils/global_search.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.pets,
    required this.customVets,
    required this.customShelters,
    required this.customContacts,
    required this.medicalRecords,
    required this.onSelectResult,
    this.reminders = const <CareReminder>[],
    this.initialQuery = '',
  });

  final List<PetProfile> pets;
  final List<VetHospital> customVets;
  final List<EmergencyShelter> customShelters;
  final List<EmergencyContact> customContacts;
  final List<MedicalRecord> medicalRecords;
  final List<CareReminder> reminders;
  final ValueChanged<SearchResultItem> onSelectResult;
  final String initialQuery;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _controller;
  SearchCategory? _categoryFilter;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applySuggestion(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    setState(() => _query = value);
  }

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _query = '';
      _categoryFilter = null;
    });
  }

  Color _colorForCategory(SearchCategory category, ColorScheme colors) {
    switch (category) {
      case SearchCategory.pet:
        return AppTheme.primaryCoral;
      case SearchCategory.guide:
        return const Color(0xFFB33939);
      case SearchCategory.safety:
        return const Color(0xFF1A5F7A);
      case SearchCategory.vet:
        return AppTheme.secondaryTeal;
      case SearchCategory.shelter:
        return const Color(0xFF0F766E);
      case SearchCategory.contact:
        return colors.error;
      case SearchCategory.medical:
        return const Color(0xFF4F46E5);
      case SearchCategory.reminder:
        return AppTheme.primaryCoral;
      case SearchCategory.learning:
        return const Color(0xFF4338CA);
    }
  }

  IconData _iconForCategory(SearchCategory category) {
    switch (category) {
      case SearchCategory.pet:
        return Icons.pets_rounded;
      case SearchCategory.guide:
        return Icons.health_and_safety_rounded;
      case SearchCategory.safety:
        return Icons.shield_rounded;
      case SearchCategory.vet:
        return Icons.local_hospital_rounded;
      case SearchCategory.shelter:
        return Icons.home_work_rounded;
      case SearchCategory.contact:
        return Icons.contact_phone_rounded;
      case SearchCategory.medical:
        return Icons.medical_information_rounded;
      case SearchCategory.reminder:
        return Icons.notifications_active_rounded;
      case SearchCategory.learning:
        return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasQuery = _query.trim().isNotEmpty;
    final results = GlobalSearchEngine.search(
      query: _query,
      pets: widget.pets,
      customVets: widget.customVets,
      customShelters: widget.customShelters,
      customContacts: widget.customContacts,
      medicalRecords: widget.medicalRecords,
      reminders: widget.reminders,
      categoryFilter: _categoryFilter,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            key: const Key('global_search_field'),
            controller: _controller,
            autofocus: widget.initialQuery.isEmpty,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search pets, guides, vets, shelters...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: hasQuery
                  ? IconButton(
                      key: const Key('global_search_clear_button'),
                      tooltip: 'Clear search',
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('global_search_results_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('global_search_cat_all'),
                    label: const Text('All'),
                    selected: _categoryFilter == null,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                  ...SearchCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        key: Key('global_search_cat_${category.name}'),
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
            const SizedBox(height: 16),
            if (!hasQuery) ...[
              Text(
                'Quick searches',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: GlobalSearchEngine.quickSuggestions.map((term) {
                  return ActionChip(
                    key: Key('search_suggestion_${term.toLowerCase()}'),
                    avatar: const Icon(Icons.search_rounded, size: 16),
                    label: Text(term),
                    onPressed: () => _applySuggestion(term),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.manage_search_rounded,
                        size: 32,
                        color: AppTheme.secondaryTeal,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Search across registered pets, emergency guides, flood/fire/quake safety, vet hospitals, shelters, contacts, and medical records.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (results.isEmpty) ...[
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 38,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No results for "${_query.trim()}"',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try another keyword or clear the category filter.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _clearSearch,
                        child: const Text('Clear search'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '${results.length} result${results.length == 1 ? '' : 's'} found',
                  key: const Key('global_search_count'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ...results.map((item) {
                final accent = _colorForCategory(item.category, colors);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    key: Key(item.id),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onSelectResult(item),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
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
                                _iconForCategory(item.category),
                                color: accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                      if (item.badge.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: accent.withValues(
                                              alpha: 0.13,
                                            ),
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(999),
                                                ),
                                          ),
                                          child: Text(
                                            item.badge,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
