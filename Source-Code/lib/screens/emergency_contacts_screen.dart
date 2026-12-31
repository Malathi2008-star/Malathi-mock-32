import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/emergency_contact.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({
    super.key,
    this.initialCustomContacts = const <EmergencyContact>[],
    this.initialPrimaryContactId,
    this.ownerName = '',
    this.onAddContact,
    this.onRemoveContact,
    this.onSetPrimary,
  });

  final List<EmergencyContact> initialCustomContacts;
  final String? initialPrimaryContactId;
  final String ownerName;
  final Future<List<EmergencyContact>> Function(EmergencyContact contact)?
      onAddContact;
  final Future<List<EmergencyContact>> Function(String contactId)?
      onRemoveContact;
  final Future<void> Function(String? contactId)? onSetPrimary;

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<EmergencyContact> _customContacts;
  String? _primaryContactId;
  ContactCategory? _categoryFilter;
  bool _onlyCustom = false;
  String _searchQuery = '';

  List<EmergencyContact> get _allContacts => <EmergencyContact>[
        ..._customContacts,
        ...EmergencyContactDefaults.sampleContacts,
      ];

  List<EmergencyContact> get _filteredContacts {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _allContacts.where((contact) {
      if (_onlyCustom && !contact.isCustom) {
        return false;
      }
      if (_categoryFilter != null && contact.category != _categoryFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return contact.name.toLowerCase().contains(query) ||
          contact.role.toLowerCase().contains(query) ||
          contact.phone.toLowerCase().contains(query) ||
          contact.category.label.toLowerCase().contains(query);
    }).toList();

    if (_primaryContactId != null) {
      filtered.sort((a, b) {
        final aPrimary = a.id == _primaryContactId ? 0 : 1;
        final bPrimary = b.id == _primaryContactId ? 0 : 1;
        return aPrimary.compareTo(bPrimary);
      });
    }
    return filtered;
  }

  @override
  void initState() {
    super.initState();
    _customContacts = List<EmergencyContact>.from(widget.initialCustomContacts);
    _primaryContactId = widget.initialPrimaryContactId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _accentForCategory(ContactCategory category, ColorScheme colors) {
    switch (category) {
      case ContactCategory.vet:
        return AppTheme.secondaryTeal;
      case ContactCategory.poisonControl:
        return colors.error;
      case ContactCategory.rescue:
        return AppTheme.primaryCoral;
      case ContactCategory.family:
        return const Color(0xFF4F46E5);
      case ContactCategory.authority:
        return const Color(0xFF1A5F7A);
      case ContactCategory.other:
        return colors.primary;
    }
  }

  IconData _iconForCategory(ContactCategory category) {
    switch (category) {
      case ContactCategory.vet:
        return Icons.local_hospital_rounded;
      case ContactCategory.poisonControl:
        return Icons.warning_amber_rounded;
      case ContactCategory.rescue:
        return Icons.health_and_safety_rounded;
      case ContactCategory.family:
        return Icons.person_pin_circle_rounded;
      case ContactCategory.authority:
        return Icons.support_agent_rounded;
      case ContactCategory.other:
        return Icons.phone_in_talk_rounded;
    }
  }

  Future<void> _setPrimary(EmergencyContact contact) async {
    final nextId = _primaryContactId == contact.id ? null : contact.id;
    if (widget.onSetPrimary != null) {
      await widget.onSetPrimary!(nextId);
    }
    if (!mounted) {
      return;
    }
    setState(() => _primaryContactId = nextId);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nextId == null
                ? 'Primary emergency contact cleared.'
                : '${contact.name} pinned as primary contact.',
          ),
        ),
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

  Future<void> _openAddContactSheet() async {
    final created = await showModalBottomSheet<EmergencyContact>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddEmergencyContactSheet(),
    );
    if (created == null || !mounted) {
      return;
    }

    if (widget.onAddContact != null) {
      final updated = await widget.onAddContact!(created);
      if (!mounted) {
        return;
      }
      setState(() => _customContacts = List<EmergencyContact>.from(updated));
    } else {
      setState(
        () => _customContacts = <EmergencyContact>[created, ..._customContacts],
      );
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Saved "${created.name}".')),
      );
  }

  Future<void> _removeContact(EmergencyContact contact) async {
    if (widget.onRemoveContact != null) {
      final updated = await widget.onRemoveContact!(contact.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _customContacts = List<EmergencyContact>.from(updated);
        if (_primaryContactId == contact.id) {
          _primaryContactId = null;
        }
      });
    } else {
      setState(() {
        _customContacts.removeWhere((entry) => entry.id == contact.id);
        if (_primaryContactId == contact.id) {
          _primaryContactId = null;
        }
      });
    }

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Removed "${contact.name}".')),
      );
  }

  String _formatContactsSummary() {
    final buffer = StringBuffer()..writeln('PETREADY EMERGENCY CONTACTS');
    if (widget.ownerName.trim().isNotEmpty) {
      buffer.writeln('Household: ${widget.ownerName.trim()}');
    }
    buffer.writeln('');
    for (final contact in _allContacts) {
      final primaryTag = contact.id == _primaryContactId ? ' [PRIMARY]' : '';
      buffer
        ..writeln('${contact.name}$primaryTag (${contact.category.label})')
        ..writeln('  Phone: ${contact.phone} | Hours: ${contact.availability}');
      if (contact.altPhone.trim().isNotEmpty) {
        buffer.writeln('  Alt: ${contact.altPhone.trim()}');
      }
    }
    return buffer.toString().trim();
  }

  Future<void> _openShareCard() async {
    final summary = _formatContactsSummary();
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
                  'Emergency Contact Card',
                  style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Copy and print or share with family members and pet sitters.',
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
                    key: const Key('contacts_summary_text'),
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
                          content: Text('Emergency contacts copied to clipboard.'),
                        ),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy all contacts'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openContactDetail(EmergencyContact contact) async {
    final isPrimary = _primaryContactId == contact.id;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colors = theme.colorScheme;
        final accent = _accentForCategory(contact.category, colors);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  contact.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _ContactBadge(
                      label: contact.category.label,
                      color: accent,
                    ),
                    _ContactBadge(
                      label: contact.availability,
                      color: AppTheme.secondaryTeal,
                    ),
                    if (isPrimary)
                      const _ContactBadge(
                        label: 'Primary',
                        color: AppTheme.primaryCoral,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _ContactDetailRow(
                  icon: Icons.badge_outlined,
                  label: 'Role',
                  value: contact.role,
                ),
                _ContactDetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Primary phone',
                  value: contact.phone,
                  onCopy: () => _copyText('Phone number', contact.phone),
                ),
                if (contact.altPhone.trim().isNotEmpty)
                  _ContactDetailRow(
                    icon: Icons.call_outlined,
                    label: 'Alternate phone',
                    value: contact.altPhone,
                    onCopy: () =>
                        _copyText('Alternate phone', contact.altPhone),
                  ),
                if (contact.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Text(contact.notes.trim()),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _setPrimary(contact);
                  },
                  icon: Icon(
                    isPrimary ? Icons.star_outline_rounded : Icons.star_rounded,
                  ),
                  label: Text(
                    isPrimary
                        ? 'Remove as primary contact'
                        : 'Set as primary contact',
                  ),
                ),
                if (contact.isCustom) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error),
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _removeContact(contact);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove contact'),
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
      _categoryFilter = null;
      _onlyCustom = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final contacts = _filteredContacts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        actions: [
          IconButton(
            key: const Key('share_contacts_button'),
            tooltip: 'View & copy contact card',
            onPressed: _openShareCard,
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_contact_button'),
        onPressed: _openAddContactSheet,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add contact'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('emergency_contacts_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.errorContainer.withValues(alpha: 0.70),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.phone_in_talk_rounded,
                    color: colors.onErrorContainer,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Entries marked (Sample) are offline placeholder numbers. Add your verified local vet, rescue, and backup neighbor contacts.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('contact_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search name, role, phone, or category',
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
                  key: const Key('contact_filter_custom'),
                  label: Text('My contacts (${_customContacts.length})'),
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
                    key: const Key('contact_category_all'),
                    label: const Text('All'),
                    selected: _categoryFilter == null,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                  ...ContactCategory.values.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        key: Key('contact_category_${category.name}'),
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
            if (contacts.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Icon(
                        Icons.contact_phone_outlined,
                        size: 36,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No matching emergency contacts',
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
              ...contacts.map((contact) {
                final isPrimary = _primaryContactId == contact.id;
                final accent = _accentForCategory(contact.category, colors);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('contact_card_${contact.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      side: isPrimary
                          ? const BorderSide(
                              color: AppTheme.primaryCoral,
                              width: 1.5,
                            )
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      onTap: () => _openContactDetail(contact),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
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
                                _iconForCategory(contact.category),
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contact.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    contact.role,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _ContactBadge(
                                        label: contact.phone,
                                        color: accent,
                                      ),
                                      _ContactBadge(
                                        label: contact.availability,
                                        color: AppTheme.secondaryTeal,
                                      ),
                                      if (isPrimary)
                                        const _ContactBadge(
                                          label: 'Primary',
                                          color: AppTheme.primaryCoral,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  key: Key('primary_contact_${contact.id}'),
                                  tooltip: isPrimary
                                      ? 'Primary contact'
                                      : 'Set as primary contact',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _setPrimary(contact),
                                  icon: Icon(
                                    isPrimary
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: isPrimary
                                        ? AppTheme.primaryCoral
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                                IconButton(
                                  key: Key('copy_contact_${contact.id}'),
                                  tooltip: 'Copy phone number',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _copyText(
                                    'Phone number',
                                    contact.phone,
                                  ),
                                  icon: Icon(
                                    Icons.copy_rounded,
                                    size: 18,
                                    color: colors.onSurfaceVariant,
                                  ),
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

class _ContactBadge extends StatelessWidget {
  const _ContactBadge({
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

class _ContactDetailRow extends StatelessWidget {
  const _ContactDetailRow({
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

class _AddEmergencyContactSheet extends StatefulWidget {
  const _AddEmergencyContactSheet();

  @override
  State<_AddEmergencyContactSheet> createState() =>
      _AddEmergencyContactSheetState();
}

class _AddEmergencyContactSheetState extends State<_AddEmergencyContactSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _availabilityController = TextEditingController(text: '24/7');
  final _notesController = TextEditingController();
  ContactCategory _category = ContactCategory.family;

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _availabilityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateOptionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return Validators.validateMobileNumber(trimmed);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final contact = EmergencyContact(
      id: 'contact_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      role: _roleController.text.trim(),
      phone: _phoneController.text.trim(),
      altPhone: _altPhoneController.text.trim(),
      availability: _availabilityController.text.trim().isEmpty
          ? 'Call / SMS'
          : _availabilityController.text.trim(),
      category: _category,
      notes: _notesController.text.trim(),
      isCustom: true,
    );
    Navigator.of(context).pop(contact);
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
                'Add emergency contact',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('contact_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the contact name.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Contact name *',
                  hintText: 'Dr. Kavya Nair',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('contact_role_field'),
                controller: _roleController,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the role or relationship.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Role / relationship *',
                  hintText: 'Primary Veterinarian',
                  prefixIcon: Icon(Icons.badge_outlined),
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
                children: ContactCategory.values.map((category) {
                  return ChoiceChip(
                    key: Key('add_contact_category_${category.name}'),
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('contact_phone_field'),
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
                key: const Key('contact_alt_phone_field'),
                controller: _altPhoneController,
                keyboardType: TextInputType.phone,
                validator: _validateOptionalPhone,
                decoration: const InputDecoration(
                  labelText: 'Alternate phone (optional)',
                  hintText: '+91 98765 11111',
                  prefixIcon: Icon(Icons.call_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('contact_availability_field'),
                controller: _availabilityController,
                decoration: const InputDecoration(
                  labelText: 'Availability',
                  hintText: '24/7 or 9 AM - 9 PM',
                  prefixIcon: Icon(Icons.schedule_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('contact_notes_field'),
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Has spare house key for pet pickup',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('save_contact_button'),
                onPressed: _save,
                child: const Text('Save contact'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
