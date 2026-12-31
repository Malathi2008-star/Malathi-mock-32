import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vet_hospital.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class VetHospitalsScreen extends StatefulWidget {
  const VetHospitalsScreen({
    super.key,
    this.initialCustomHospitals = const <VetHospital>[],
    this.initialPreferredVetId,
    this.onAddHospital,
    this.onRemoveHospital,
    this.onSetPreferred,
  });

  final List<VetHospital> initialCustomHospitals;
  final String? initialPreferredVetId;
  final Future<List<VetHospital>> Function(VetHospital hospital)? onAddHospital;
  final Future<List<VetHospital>> Function(String hospitalId)? onRemoveHospital;
  final Future<void> Function(String? hospitalId)? onSetPreferred;

  @override
  State<VetHospitalsScreen> createState() => _VetHospitalsScreenState();
}

class _VetHospitalsScreenState extends State<VetHospitalsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<VetHospital> _customHospitals;
  String? _preferredVetId;
  bool _only24Hours = false;
  bool _onlyCustom = false;
  String _searchQuery = '';

  List<VetHospital> get _allHospitals => <VetHospital>[
        ..._customHospitals,
        ...VetDirectoryDefaults.sampleHospitals,
      ];

  List<VetHospital> get _filteredHospitals {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _allHospitals.where((hospital) {
      if (_only24Hours && !hospital.isOpen24Hours) {
        return false;
      }
      if (_onlyCustom && !hospital.isCustom) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return hospital.name.toLowerCase().contains(query) ||
          hospital.address.toLowerCase().contains(query) ||
          hospital.phone.toLowerCase().contains(query) ||
          hospital.services.any((s) => s.toLowerCase().contains(query));
    }).toList();

    // Pin the user's preferred clinic to the top of the list.
    if (_preferredVetId != null) {
      filtered.sort((a, b) {
        final aPref = a.id == _preferredVetId ? 0 : 1;
        final bPref = b.id == _preferredVetId ? 0 : 1;
        return aPref.compareTo(bPref);
      });
    }
    return filtered;
  }

  @override
  void initState() {
    super.initState();
    _customHospitals = List<VetHospital>.from(widget.initialCustomHospitals);
    _preferredVetId = widget.initialPreferredVetId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _setPreferred(VetHospital hospital) async {
    final nextId = _preferredVetId == hospital.id ? null : hospital.id;
    if (widget.onSetPreferred != null) {
      await widget.onSetPreferred!(nextId);
    }
    if (!mounted) {
      return;
    }
    setState(() => _preferredVetId = nextId);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nextId == null
                ? 'Preferred clinic cleared.'
                : '${hospital.name} saved as primary vet.',
          ),
        ),
      );
  }

  Future<void> _openAddHospitalSheet() async {
    final created = await showModalBottomSheet<VetHospital>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddVetHospitalSheet(),
    );
    if (created == null || !mounted) {
      return;
    }

    if (widget.onAddHospital != null) {
      final updated = await widget.onAddHospital!(created);
      if (!mounted) {
        return;
      }
      setState(() => _customHospitals = List<VetHospital>.from(updated));
    } else {
      setState(
        () => _customHospitals = <VetHospital>[created, ..._customHospitals],
      );
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added "${created.name}".')),
      );
  }

  Future<void> _removeHospital(VetHospital hospital) async {
    if (widget.onRemoveHospital != null) {
      final updated = await widget.onRemoveHospital!(hospital.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _customHospitals = List<VetHospital>.from(updated);
        if (_preferredVetId == hospital.id) {
          _preferredVetId = null;
        }
      });
    } else {
      setState(() {
        _customHospitals.removeWhere((entry) => entry.id == hospital.id);
        if (_preferredVetId == hospital.id) {
          _preferredVetId = null;
        }
      });
    }

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Removed "${hospital.name}".')),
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

  Future<void> _openHospitalDetail(VetHospital hospital) async {
    final isPreferred = _preferredVetId == hospital.id;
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
                  hospital.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (hospital.isOpen24Hours)
                      _TagChip(
                        label: 'Open 24/7',
                        color: colors.error,
                      ),
                    if (isPreferred)
                      const _TagChip(
                        label: 'Primary Vet',
                        color: AppTheme.primaryCoral,
                      ),
                    if (hospital.isCustom)
                      const _TagChip(
                        label: 'Saved Clinic',
                        color: AppTheme.secondaryTeal,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _HospitalDetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: hospital.address,
                  onCopy: () => _copyText('Address', hospital.address),
                ),
                _HospitalDetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: hospital.phone,
                  onCopy: () => _copyText('Phone number', hospital.phone),
                ),
                _HospitalDetailRow(
                  icon: Icons.schedule_rounded,
                  label: 'Hours',
                  value: hospital.hours,
                ),
                if (hospital.services.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Services',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: hospital.services
                        .map((service) => Chip(label: Text(service)))
                        .toList(),
                  ),
                ],
                if (hospital.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Text(hospital.notes.trim()),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _setPreferred(hospital);
                  },
                  icon: Icon(
                    isPreferred ? Icons.star_outline_rounded : Icons.star_rounded,
                  ),
                  label: Text(
                    isPreferred ? 'Remove as primary vet' : 'Set as primary vet',
                  ),
                ),
                if (hospital.isCustom) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error),
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _removeHospital(hospital);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove clinic'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hospitals = _filteredHospitals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Veterinary Hospitals'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_vet_hospital_button'),
        onPressed: _openAddHospitalSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add clinic'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('vet_hospitals_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.secondaryTeal.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.secondaryTeal,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Entries marked (Sample) are offline demo listings. Tap "Add clinic" to store your verified local vet hospitals.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.secondaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('vet_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search hospital, service, or area',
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
                  key: const Key('vet_filter_24h'),
                  label: const Text('24/7 Emergency'),
                  selected: _only24Hours,
                  onSelected: (selected) =>
                      setState(() => _only24Hours = selected),
                ),
                FilterChip(
                  key: const Key('vet_filter_custom'),
                  label: Text('My clinics (${_customHospitals.length})'),
                  selected: _onlyCustom,
                  onSelected: (selected) =>
                      setState(() => _onlyCustom = selected),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (hospitals.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.local_hospital_outlined,
                        size: 36,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No matching veterinary clinics',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _only24Hours = false;
                            _onlyCustom = false;
                          });
                        },
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...hospitals.map((hospital) {
                final isPreferred = _preferredVetId == hospital.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('vet_card_${hospital.id}'),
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
                      onTap: () => _openHospitalDetail(hospital),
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
                                    color: (hospital.isOpen24Hours
                                            ? colors.error
                                            : AppTheme.secondaryTeal)
                                        .withValues(alpha: 0.14),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(14),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.local_hospital_rounded,
                                    color: hospital.isOpen24Hours
                                        ? colors.error
                                        : AppTheme.secondaryTeal,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hospital.name,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        hospital.address,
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
                                  key: Key('prefer_vet_${hospital.id}'),
                                  tooltip: isPreferred
                                      ? 'Primary vet'
                                      : 'Set as primary vet',
                                  onPressed: () => _setPreferred(hospital),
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
                                if (hospital.isOpen24Hours)
                                  _TagChip(
                                    label: '24/7 Emergency',
                                    color: colors.error,
                                  ),
                                if (isPreferred)
                                  const _TagChip(
                                    label: 'Primary',
                                    color: AppTheme.primaryCoral,
                                  ),
                                _TagChip(
                                  label: hospital.phone,
                                  color: AppTheme.secondaryTeal,
                                ),
                              ],
                            ),
                            if (hospital.services.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                hospital.services.take(3).join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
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

class _TagChip extends StatelessWidget {
  const _TagChip({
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

class _HospitalDetailRow extends StatelessWidget {
  const _HospitalDetailRow({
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

class _AddVetHospitalSheet extends StatefulWidget {
  const _AddVetHospitalSheet();

  @override
  State<_AddVetHospitalSheet> createState() => _AddVetHospitalSheetState();
}

class _AddVetHospitalSheetState extends State<_AddVetHospitalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _hoursController = TextEditingController(text: 'Open 24 hours, 7 days');
  final _servicesController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isOpen24Hours = true;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _hoursController.dispose();
    _servicesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final services = _servicesController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    final hospital = VetHospital(
      id: 'vet_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      hours: _hoursController.text.trim().isEmpty
          ? (_isOpen24Hours ? 'Open 24 hours' : 'Call for hours')
          : _hoursController.text.trim(),
      isOpen24Hours: _isOpen24Hours,
      services: services,
      notes: _notesController.text.trim(),
      isCustom: true,
    );
    Navigator.of(context).pop(hospital);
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
                'Add veterinary clinic',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('vet_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the hospital name.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Hospital / clinic name *',
                  hintText: 'Apex Animal Care Hospital',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vet_address_field'),
                controller: _addressController,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the address.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Address *',
                  hintText: '12 Main Rd, Near Park',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vet_phone_field'),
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
                key: const Key('vet_hours_field'),
                controller: _hoursController,
                decoration: const InputDecoration(
                  labelText: 'Operating hours',
                  hintText: 'Mon-Sun, 8 AM - 10 PM',
                  prefixIcon: Icon(Icons.schedule_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vet_services_field'),
                controller: _servicesController,
                decoration: const InputDecoration(
                  labelText: 'Services (comma-separated)',
                  hintText: 'Emergency ICU, Surgery, X-Ray',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('vet_notes_field'),
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Park behind entrance gate B',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Open 24/7 for emergencies'),
                value: _isOpen24Hours,
                onChanged: (value) => setState(() => _isOpen24Hours = value),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('save_vet_hospital_button'),
                onPressed: _save,
                child: const Text('Save clinic'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
