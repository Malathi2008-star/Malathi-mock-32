import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/emergency_shelter.dart';
import '../models/pet_content.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class EmergencySheltersScreen extends StatefulWidget {
  const EmergencySheltersScreen({
    super.key,
    this.initialCustomShelters = const <EmergencyShelter>[],
    this.initialPreferredShelterId,
    this.onAddShelter,
    this.onRemoveShelter,
    this.onSetPreferred,
    this.onUseInEvacPlan,
  });

  final List<EmergencyShelter> initialCustomShelters;
  final String? initialPreferredShelterId;
  final Future<List<EmergencyShelter>> Function(EmergencyShelter shelter)?
      onAddShelter;
  final Future<List<EmergencyShelter>> Function(String shelterId)?
      onRemoveShelter;
  final Future<void> Function(String? shelterId)? onSetPreferred;
  final Future<void> Function(EmergencyShelter shelter)? onUseInEvacPlan;

  @override
  State<EmergencySheltersScreen> createState() =>
      _EmergencySheltersScreenState();
}

class _EmergencySheltersScreenState extends State<EmergencySheltersScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<EmergencyShelter> _customShelters;
  String? _preferredShelterId;
  PetSpecies? _speciesFilter;
  bool _only24Hours = false;
  bool _onlyCustom = false;
  String _searchQuery = '';

  List<EmergencyShelter> get _allShelters => <EmergencyShelter>[
        ..._customShelters,
        ...EmergencyShelterDefaults.sampleShelters,
      ];

  List<EmergencyShelter> get _filteredShelters {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _allShelters.where((shelter) {
      if (_only24Hours && !shelter.isOpen24Hours) {
        return false;
      }
      if (_onlyCustom && !shelter.isCustom) {
        return false;
      }
      if (_speciesFilter != null &&
          !shelter.acceptedSpecies.contains(_speciesFilter)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return shelter.name.toLowerCase().contains(query) ||
          shelter.address.toLowerCase().contains(query) ||
          shelter.phone.toLowerCase().contains(query) ||
          shelter.amenities.any((a) => a.toLowerCase().contains(query)) ||
          shelter.acceptedSpecies.any(
            (s) => s.label.toLowerCase().contains(query),
          );
    }).toList();

    if (_preferredShelterId != null) {
      filtered.sort((a, b) {
        final aPref = a.id == _preferredShelterId ? 0 : 1;
        final bPref = b.id == _preferredShelterId ? 0 : 1;
        return aPref.compareTo(bPref);
      });
    }
    return filtered;
  }

  @override
  void initState() {
    super.initState();
    _customShelters = List<EmergencyShelter>.from(widget.initialCustomShelters);
    _preferredShelterId = widget.initialPreferredShelterId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _setPreferred(EmergencyShelter shelter) async {
    final nextId = _preferredShelterId == shelter.id ? null : shelter.id;
    if (widget.onSetPreferred != null) {
      await widget.onSetPreferred!(nextId);
    }
    if (!mounted) {
      return;
    }
    setState(() => _preferredShelterId = nextId);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nextId == null
                ? 'Primary shelter cleared.'
                : '${shelter.name} saved as primary shelter.',
          ),
        ),
      );
  }

  Future<void> _openAddShelterSheet() async {
    final created = await showModalBottomSheet<EmergencyShelter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddShelterSheet(),
    );
    if (created == null || !mounted) {
      return;
    }

    if (widget.onAddShelter != null) {
      final updated = await widget.onAddShelter!(created);
      if (!mounted) {
        return;
      }
      setState(() => _customShelters = List<EmergencyShelter>.from(updated));
    } else {
      setState(
        () => _customShelters = <EmergencyShelter>[created, ..._customShelters],
      );
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added "${created.name}".')),
      );
  }

  Future<void> _removeShelter(EmergencyShelter shelter) async {
    if (widget.onRemoveShelter != null) {
      final updated = await widget.onRemoveShelter!(shelter.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _customShelters = List<EmergencyShelter>.from(updated);
        if (_preferredShelterId == shelter.id) {
          _preferredShelterId = null;
        }
      });
    } else {
      setState(() {
        _customShelters.removeWhere((entry) => entry.id == shelter.id);
        if (_preferredShelterId == shelter.id) {
          _preferredShelterId = null;
        }
      });
    }

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Removed "${shelter.name}".')),
      );
  }

  Future<void> _copyText(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label copied to clipboard.')),
      );
  }

  Future<void> _openShelterDetail(EmergencyShelter shelter) async {
    final isPreferred = _preferredShelterId == shelter.id;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colors = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  shelter.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (shelter.isOpen24Hours)
                      _ShelterBadge(
                        label: '24/7 Intake',
                        color: AppTheme.secondaryTeal,
                      ),
                    if (isPreferred)
                      const _ShelterBadge(
                        label: 'Primary Shelter',
                        color: AppTheme.primaryCoral,
                      ),
                    if (shelter.isCustom)
                      const _ShelterBadge(
                        label: 'Saved',
                        color: AppTheme.secondaryTeal,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _ShelterDetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: shelter.address,
                  onCopy: () => _copyText('Address', shelter.address),
                ),
                _ShelterDetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: shelter.phone,
                  onCopy: () => _copyText('Phone number', shelter.phone),
                ),
                if (shelter.capacity.trim().isNotEmpty)
                  _ShelterDetailRow(
                    icon: Icons.meeting_room_outlined,
                    label: 'Capacity',
                    value: shelter.capacity,
                  ),
                if (shelter.acceptedSpecies.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Accepted pets',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: shelter.acceptedSpecies
                        .map((s) => Chip(label: Text(s.label)))
                        .toList(),
                  ),
                ],
                if (shelter.amenities.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Amenities',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: shelter.amenities
                        .map((item) => Chip(label: Text(item)))
                        .toList(),
                  ),
                ],
                if (shelter.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Text(shelter.notes.trim()),
                  ),
                ],
                const SizedBox(height: 18),
                if (widget.onUseInEvacPlan != null) ...[
                  FilledButton.icon(
                    key: const Key('use_shelter_in_evac_plan_button'),
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await widget.onUseInEvacPlan!(shelter);
                      if (!mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Set "${shelter.name}" in your Evacuation Planner.',
                            ),
                          ),
                        );
                    },
                    icon: const Icon(Icons.directions_run_rounded),
                    label: const Text('Use in Evacuation Plan'),
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _setPreferred(shelter);
                  },
                  icon: Icon(
                    isPreferred ? Icons.star_outline_rounded : Icons.star_rounded,
                  ),
                  label: Text(
                    isPreferred
                        ? 'Remove as primary shelter'
                        : 'Set as primary shelter',
                  ),
                ),
                if (shelter.isCustom) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error),
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _removeShelter(shelter);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove shelter'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _speciesFilter = null;
      _only24Hours = false;
      _onlyCustom = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shelters = _filteredShelters;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Shelters'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_shelter_button'),
        onPressed: _openAddShelterSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add shelter'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('emergency_shelters_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.secondaryTeal, Color(0xFF154E4D)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.home_work_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'PET-FRIENDLY SHELTERS',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Safe places ready for you & your pets',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Entries marked (Sample) are offline demo listings. Verify availability and save your trusted local shelters.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('shelter_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search shelter, area, amenity, or pet type',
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
              children: [
                FilterChip(
                  key: const Key('shelter_filter_24h'),
                  label: const Text('24/7 Intake'),
                  selected: _only24Hours,
                  onSelected: (selected) =>
                      setState(() => _only24Hours = selected),
                ),
                FilterChip(
                  key: const Key('shelter_filter_custom'),
                  label: Text('My shelters (${_customShelters.length})'),
                  selected: _onlyCustom,
                  onSelected: (selected) =>
                      setState(() => _onlyCustom = selected),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('shelter_species_all'),
                    label: const Text('All pets'),
                    selected: _speciesFilter == null,
                    onSelected: (_) => setState(() => _speciesFilter = null),
                  ),
                  ...PetSpecies.values.map(
                    (species) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        key: Key('shelter_species_${species.name}'),
                        label: Text(species.label),
                        selected: _speciesFilter == species,
                        onSelected: (_) => setState(
                          () => _speciesFilter =
                              _speciesFilter == species ? null : species,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (shelters.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.home_work_outlined,
                        size: 36,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No matching emergency shelters',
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
              ...shelters.map((shelter) {
                final isPreferred = _preferredShelterId == shelter.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('shelter_card_${shelter.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      side: isPreferred
                          ? const BorderSide(
                              color: AppTheme.primaryCoral,
                              width: 1.5,
                            )
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      onTap: () => _openShelterDetail(shelter),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppTheme.secondaryTeal.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(14),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.home_work_rounded,
                                    color: AppTheme.secondaryTeal,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        shelter.name,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        shelter.address,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  key: Key('prefer_shelter_${shelter.id}'),
                                  tooltip: isPreferred
                                      ? 'Primary shelter'
                                      : 'Set as primary shelter',
                                  onPressed: () => _setPreferred(shelter),
                                  icon: Icon(
                                    isPreferred
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: isPreferred
                                        ? AppTheme.primaryCoral
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (shelter.isOpen24Hours)
                                  const _ShelterBadge(
                                    label: '24/7 Intake',
                                    color: AppTheme.secondaryTeal,
                                  ),
                                if (isPreferred)
                                  const _ShelterBadge(
                                    label: 'Primary',
                                    color: AppTheme.primaryCoral,
                                  ),
                                _ShelterBadge(
                                  label: shelter.phone,
                                  color: colors.primary,
                                ),
                              ],
                            ),
                            if (shelter.acceptedSpecies.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Accepts: ${shelter.acceptedSpecies.map((s) => s.label).join(', ')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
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

class _ShelterBadge extends StatelessWidget {
  const _ShelterBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _ShelterDetailRow extends StatelessWidget {
  const _ShelterDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.secondaryTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              tooltip: 'Copy $label',
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 18),
            ),
        ],
      ),
    );
  }
}

class _AddShelterSheet extends StatefulWidget {
  const _AddShelterSheet();

  @override
  State<_AddShelterSheet> createState() => _AddShelterSheetState();
}

class _AddShelterSheetState extends State<_AddShelterSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _capacityController = TextEditingController();
  final _amenitiesController = TextEditingController();
  final _notesController = TextEditingController();
  final Set<PetSpecies> _selectedSpecies = <PetSpecies>{
    PetSpecies.dog,
    PetSpecies.cat,
  };
  bool _isOpen24Hours = true;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _capacityController.dispose();
    _amenitiesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final amenities = _amenitiesController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    final shelter = EmergencyShelter(
      id: 'shelter_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      capacity: _capacityController.text.trim(),
      isOpen24Hours: _isOpen24Hours,
      acceptedSpecies: _selectedSpecies.isEmpty
          ? const <PetSpecies>[PetSpecies.dog, PetSpecies.cat]
          : _selectedSpecies.toList(),
      amenities: amenities,
      notes: _notesController.text.trim(),
      isCustom: true,
    );
    Navigator.of(context).pop(shelter);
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
                'Add emergency shelter',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('shelter_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the shelter name.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Shelter name *',
                  hintText: 'Oakwood Pet Lodge',
                  prefixIcon: Icon(Icons.home_work_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shelter_address_field'),
                controller: _addressController,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the address.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Address *',
                  hintText: '24 Hilltop Road',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shelter_phone_field'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: Validators.validateMobileNumber,
                decoration: const InputDecoration(
                  labelText: 'Phone number *',
                  hintText: '+91 98765 43210',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shelter_capacity_field'),
                controller: _capacityController,
                decoration: const InputDecoration(
                  labelText: 'Capacity (optional)',
                  hintText: '20 pets • Indoor kennels',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Accepted pets',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: PetSpecies.values.map((species) {
                  final selected = _selectedSpecies.contains(species);
                  return FilterChip(
                    key: Key('add_shelter_species_${species.name}'),
                    label: Text(species.label),
                    selected: selected,
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _selectedSpecies.add(species);
                        } else {
                          _selectedSpecies.remove(species);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shelter_amenities_field'),
                controller: _amenitiesController,
                decoration: const InputDecoration(
                  labelText: 'Amenities (comma-separated)',
                  hintText: 'A/C Rooms, Fresh Water, Parking',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shelter_notes_field'),
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Bring vaccination card & carrier',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('24/7 emergency intake'),
                value: _isOpen24Hours,
                onChanged: (value) => setState(() => _isOpen24Hours = value),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('save_shelter_button'),
                onPressed: _save,
                child: const Text('Save shelter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
