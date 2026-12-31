import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/medical_record.dart';
import '../models/pet_content.dart';
import '../theme/app_theme.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({
    super.key,
    required this.pets,
    required this.initialRecords,
    required this.onAddRecord,
    required this.onUpdateRecord,
    required this.onRemoveRecord,
    this.initialPetId,
    this.ownerName = '',
  });

  final List<PetProfile> pets;
  final List<MedicalRecord> initialRecords;
  final Future<List<MedicalRecord>> Function(MedicalRecord record) onAddRecord;
  final Future<List<MedicalRecord>> Function(MedicalRecord record)
      onUpdateRecord;
  final Future<List<MedicalRecord>> Function(String recordId) onRemoveRecord;
  final String? initialPetId;
  final String ownerName;

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<MedicalRecord> _records;
  String? _petFilterId;
  MedicalRecordType? _typeFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _records = List<MedicalRecord>.from(widget.initialRecords);
    _petFilterId = widget.initialPetId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _petNameFor(String petId) {
    for (final pet in widget.pets) {
      if (pet.id == petId) {
        return pet.name;
      }
    }
    return 'Unknown pet';
  }

  Color _colorForType(MedicalRecordType type, ColorScheme colors) {
    switch (type) {
      case MedicalRecordType.vaccination:
        return AppTheme.secondaryTeal;
      case MedicalRecordType.checkup:
        return const Color(0xFF1A5F7A);
      case MedicalRecordType.medication:
        return AppTheme.primaryCoral;
      case MedicalRecordType.surgery:
        return colors.error;
      case MedicalRecordType.allergy:
        return const Color(0xFFB45309);
      case MedicalRecordType.labResult:
        return const Color(0xFF4F46E5);
    }
  }

  IconData _iconForType(MedicalRecordType type) {
    switch (type) {
      case MedicalRecordType.vaccination:
        return Icons.vaccines_rounded;
      case MedicalRecordType.checkup:
        return Icons.monitor_heart_rounded;
      case MedicalRecordType.medication:
        return Icons.medication_rounded;
      case MedicalRecordType.surgery:
        return Icons.local_hospital_rounded;
      case MedicalRecordType.allergy:
        return Icons.warning_amber_rounded;
      case MedicalRecordType.labResult:
        return Icons.science_outlined;
    }
  }

  List<MedicalRecord> get _filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return _records.where((record) {
      if (_petFilterId != null && record.petId != _petFilterId) {
        return false;
      }
      if (_typeFilter != null && record.type != _typeFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return record.title.toLowerCase().contains(query) ||
          record.type.label.toLowerCase().contains(query) ||
          record.vetName.toLowerCase().contains(query) ||
          record.clinicName.toLowerCase().contains(query) ||
          record.dosage.toLowerCase().contains(query) ||
          record.notes.toLowerCase().contains(query) ||
          _petNameFor(record.petId).toLowerCase().contains(query);
    }).toList();
  }

  int get _vaccinationCount =>
      _records.where((r) => r.type == MedicalRecordType.vaccination).length;

  int get _medicationCount =>
      _records.where((r) => r.type == MedicalRecordType.medication).length;

  int get _dueCount => _records.where((r) => r.hasDueDate).length;

  Future<void> _openRecordForm({MedicalRecord? existing}) async {
    if (widget.pets.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please register a pet first to add medical records.'),
          ),
        );
      return;
    }

    final savedRecord = await showModalBottomSheet<MedicalRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _MedicalRecordFormSheet(
        pets: widget.pets,
        initialPetId: _petFilterId ?? widget.pets.first.id,
        existing: existing,
      ),
    );
    if (savedRecord == null || !mounted) {
      return;
    }

    final updated = existing == null
        ? await widget.onAddRecord(savedRecord)
        : await widget.onUpdateRecord(savedRecord);
    if (!mounted) {
      return;
    }
    setState(() => _records = List<MedicalRecord>.from(updated));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Added "${savedRecord.title}".'
                : 'Updated "${savedRecord.title}".',
          ),
        ),
      );
  }

  Future<void> _confirmAndDelete(MedicalRecord record) async {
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
          title: const Text('Delete record?'),
          content: Text(
            'Remove "${record.title}" from ${_petNameFor(record.petId)}\'s medical history?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_delete_medical_record_button'),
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

    final updated = await widget.onRemoveRecord(record.id);
    if (!mounted) {
      return;
    }
    setState(() => _records = List<MedicalRecord>.from(updated));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Deleted "${record.title}".')),
      );
  }

  Future<void> _openRecordDetail(MedicalRecord record) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colors = theme.colorScheme;
        final accent = _colorForType(record.type, colors);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  record.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _RecordPill(
                      label: record.type.label,
                      color: accent,
                    ),
                    _RecordPill(
                      label: _petNameFor(record.petId),
                      color: AppTheme.primaryCoral,
                    ),
                    if (record.hasDueDate)
                      _RecordPill(
                        label: 'Due ${record.nextDueDate}',
                        color: colors.error,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _RecordDetailRow(label: 'Date', value: record.date),
                if (record.hasDueDate)
                  _RecordDetailRow(
                    label: 'Next due',
                    value: record.nextDueDate,
                  ),
                if (record.vetName.trim().isNotEmpty)
                  _RecordDetailRow(label: 'Veterinarian', value: record.vetName),
                if (record.clinicName.trim().isNotEmpty)
                  _RecordDetailRow(label: 'Clinic', value: record.clinicName),
                if (record.dosage.trim().isNotEmpty)
                  _RecordDetailRow(
                    label: 'Dosage / Freq',
                    value: record.dosage,
                  ),
                if (record.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Text(record.notes.trim()),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('edit_medical_record_button'),
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _openRecordForm(existing: record);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('delete_medical_record_button'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                        ),
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _confirmAndDelete(record);
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatMedicalSummary() {
    final targetRecords = _filteredRecords;
    final buffer = StringBuffer()..writeln('PETREADY MEDICAL SUMMARY');
    if (widget.ownerName.trim().isNotEmpty) {
      buffer.writeln('Owner: ${widget.ownerName.trim()}');
    }
    buffer.writeln('Records included: ${targetRecords.length}');
    buffer.writeln('');
    for (final record in targetRecords) {
      buffer.writeln(
        '- [${record.type.label}] ${record.title} (${_petNameFor(record.petId)}) — ${record.date}',
      );
      if (record.hasDueDate) {
        buffer.writeln('  Next due: ${record.nextDueDate}');
      }
      if (record.dosage.trim().isNotEmpty) {
        buffer.writeln('  Dosage: ${record.dosage.trim()}');
      }
      if (record.vetName.trim().isNotEmpty ||
          record.clinicName.trim().isNotEmpty) {
        buffer.writeln(
          '  Vet: ${[record.vetName, record.clinicName].where((v) => v.trim().isNotEmpty).join(' @ ')}',
        );
      }
    }
    return buffer.toString().trim();
  }

  Future<void> _openSummarySheet() async {
    final summary = _formatMedicalSummary();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Shareable Medical Summary',
                  style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Useful for emergency vet visits, boarding, or evacuation shelters.',
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                        color: Theme.of(sheetContext)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(sheetContext)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.6),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                  ),
                  child: SelectableText(
                    summary,
                    key: const Key('medical_summary_text'),
                    style: const TextStyle(fontSize: 13, height: 1.45),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: summary));
                    if (!sheetContext.mounted) {
                      return;
                    }
                    Navigator.of(sheetContext).pop();
                    if (!mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Medical summary copied to clipboard.'),
                        ),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy summary'),
                ),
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
      _petFilterId = null;
      _typeFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filtered = _filteredRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
        actions: [
          IconButton(
            key: const Key('share_medical_records_button'),
            tooltip: 'View & copy medical summary',
            onPressed: _openSummarySheet,
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_medical_record_button'),
        onPressed: () => _openRecordForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add record'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('medical_records_list'),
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
                  const Text(
                    'HEALTH & VET HISTORY',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_records.length} record${_records.length == 1 ? '' : 's'} stored locally',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _MedicalStat(label: 'Vaccines', value: '$_vaccinationCount'),
                      _MedicalStat(label: 'Meds', value: '$_medicationCount'),
                      _MedicalStat(label: 'Due dates', value: '$_dueCount'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('medical_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search vaccine, medication, vet, or notes',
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
            if (widget.pets.isNotEmpty) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      key: const Key('medical_pet_filter_all'),
                      label: const Text('All pets'),
                      selected: _petFilterId == null,
                      onSelected: (_) => setState(() => _petFilterId = null),
                    ),
                    ...widget.pets.map(
                      (pet) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          key: Key('medical_pet_filter_${pet.id}'),
                          label: Text(pet.name),
                          selected: _petFilterId == pet.id,
                          onSelected: (_) => setState(
                            () => _petFilterId =
                                _petFilterId == pet.id ? null : pet.id,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('medical_type_filter_all'),
                    label: const Text('All types'),
                    selected: _typeFilter == null,
                    onSelected: (_) => setState(() => _typeFilter = null),
                  ),
                  ...MedicalRecordType.values.map(
                    (type) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        key: Key('medical_type_filter_${type.name}'),
                        label: Text(type.label),
                        selected: _typeFilter == type,
                        onSelected: (_) => setState(
                          () => _typeFilter =
                              _typeFilter == type ? null : type,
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
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.medical_information_outlined,
                        size: 38,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _records.isEmpty
                            ? 'No medical records yet'
                            : 'No matching medical records',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _records.isEmpty
                            ? 'Log vaccinations, checkups, medications, and allergies.'
                            : 'Try adjusting your search or filter chips.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      if (_records.isEmpty)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: () => _openRecordForm(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add first record'),
                        )
                      else
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear filters'),
                        ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map((record) {
                final accent = _colorForType(record.type, colors);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('medical_card_${record.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openRecordDetail(record),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(14),
                                ),
                              ),
                              child: Icon(
                                _iconForType(record.type),
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _RecordPill(
                                        label: _petNameFor(record.petId),
                                        color: AppTheme.primaryCoral,
                                      ),
                                      _RecordPill(
                                        label: record.type.label,
                                        color: accent,
                                      ),
                                      if (record.hasDueDate)
                                        _RecordPill(
                                          label: 'Due ${record.nextDueDate}',
                                          color: colors.error,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    [
                                      record.date,
                                      if (record.vetName.trim().isNotEmpty)
                                        record.vetName.trim(),
                                      if (record.dosage.trim().isNotEmpty)
                                        record.dosage.trim(),
                                    ].join(' • '),
                                    maxLines: 1,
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
        ),
      ),
    );
  }
}

class _MedicalStat extends StatelessWidget {
  const _MedicalStat({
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
          color: Colors.white.withValues(alpha: 0.16),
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
                color: Colors.white.withValues(alpha: 0.88),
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

class _RecordPill extends StatelessWidget {
  const _RecordPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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

class _RecordDetailRow extends StatelessWidget {
  const _RecordDetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicalRecordFormSheet extends StatefulWidget {
  const _MedicalRecordFormSheet({
    required this.pets,
    required this.initialPetId,
    this.existing,
  });

  final List<PetProfile> pets;
  final String initialPetId;
  final MedicalRecord? existing;

  @override
  State<_MedicalRecordFormSheet> createState() =>
      _MedicalRecordFormSheetState();
}

class _MedicalRecordFormSheetState extends State<_MedicalRecordFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _dueDateController;
  late final TextEditingController _vetController;
  late final TextEditingController _clinicController;
  late final TextEditingController _dosageController;
  late final TextEditingController _notesController;

  late String _selectedPetId;
  late MedicalRecordType _selectedType;

  @override
  void initState() {
    super.initState();
    final record = widget.existing;
    _selectedPetId = record?.petId ?? widget.initialPetId;
    if (!widget.pets.any((pet) => pet.id == _selectedPetId)) {
      _selectedPetId = widget.pets.first.id;
    }
    _selectedType = record?.type ?? MedicalRecordType.vaccination;
    _titleController = TextEditingController(text: record?.title ?? '');
    _dateController = TextEditingController(
      text: record?.date ?? _formatDate(DateTime.now()),
    );
    _dueDateController =
        TextEditingController(text: record?.nextDueDate ?? '');
    _vetController = TextEditingController(text: record?.vetName ?? '');
    _clinicController = TextEditingController(text: record?.clinicName ?? '');
    _dosageController = TextEditingController(text: record?.dosage ?? '');
    _notesController = TextEditingController(text: record?.notes ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _dueDateController.dispose();
    _vetController.dispose();
    _clinicController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2005),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      controller.text = _formatDate(picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final existing = widget.existing;
    final record = MedicalRecord(
      id: existing?.id ?? 'med_${DateTime.now().microsecondsSinceEpoch}',
      petId: _selectedPetId,
      title: _titleController.text.trim(),
      type: _selectedType,
      date: _dateController.text.trim(),
      nextDueDate: _dueDateController.text.trim(),
      vetName: _vetController.text.trim(),
      clinicName: _clinicController.text.trim(),
      dosage: _dosageController.text.trim(),
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop(record);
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
                isEditing ? 'Edit medical record' : 'Add medical record',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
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
                children: widget.pets.map((pet) {
                  return ChoiceChip(
                    key: Key('medical_form_pet_${pet.id}'),
                    label: Text(pet.name),
                    selected: _selectedPetId == pet.id,
                    onSelected: (_) => setState(() => _selectedPetId = pet.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'Record type',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: MedicalRecordType.values.map((type) {
                  return ChoiceChip(
                    key: Key('medical_form_type_${type.name}'),
                    label: Text(type.label),
                    selected: _selectedType == type,
                    onSelected: (_) => setState(() => _selectedType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('medical_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter a record title.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'Rabies Booster Shot',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('medical_date_field'),
                      controller: _dateController,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Required'
                              : null,
                      decoration: InputDecoration(
                        labelText: 'Date *',
                        hintText: '2026-12-31',
                        suffixIcon: IconButton(
                          tooltip: 'Pick date',
                          onPressed: () => _pickDate(_dateController),
                          icon: const Icon(Icons.calendar_today_outlined, size: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: const Key('medical_due_date_field'),
                      controller: _dueDateController,
                      decoration: InputDecoration(
                        labelText: 'Next due (opt)',
                        hintText: '2027-12-31',
                        suffixIcon: IconButton(
                          tooltip: 'Pick due date',
                          onPressed: () => _pickDate(_dueDateController),
                          icon: const Icon(Icons.event_outlined, size: 18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('medical_vet_field'),
                controller: _vetController,
                decoration: const InputDecoration(
                  labelText: 'Veterinarian (optional)',
                  hintText: 'Dr. Kavya Nair',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('medical_clinic_field'),
                controller: _clinicController,
                decoration: const InputDecoration(
                  labelText: 'Clinic / hospital (optional)',
                  hintText: 'City Paws Vet Hospital',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('medical_dosage_field'),
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dosage / frequency (optional)',
                  hintText: '1 tablet every 30 days',
                  prefixIcon: Icon(Icons.medication_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('medical_notes_field'),
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'No side effects observed',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('save_medical_record_button'),
                onPressed: _save,
                child: Text(isEditing ? 'Update record' : 'Save record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
