import 'package:material_ui/material_ui.dart';

import '../models/pet_content.dart';
import '../models/user_account.dart';
import '../services/pet_service.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.onSignOut,
    this.petService,
  });

  final UserAccount user;
  final VoidCallback onSignOut;
  final PetService? petService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final PetService _petService;
  int _selectedTab = 0;
  AlertSeverity? _safetyFilter;

  List<PetProfile> _pets = const <PetProfile>[];
  Set<String> _readUpdateIds = const <String>{};
  bool _isLoading = true;

  String get _displayName {
    final trimmed = widget.user.fullName.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    final prefix = widget.user.email.split('@').first;
    return prefix.isNotEmpty ? prefix : 'Pet Parent';
  }

  String get _firstName {
    final parts = _displayName.split(RegExp(r'\s+'));
    return parts.first.isNotEmpty ? parts.first : _displayName;
  }

  String get _initials {
    final parts = _displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'P';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  int get _unreadSafetyCount {
    return PetReadyContent.safetyUpdates
        .where((update) => !_readUpdateIds.contains(update.id))
        .length;
  }

  @override
  void initState() {
    super.initState();
    _petService = widget.petService ?? PetService();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final pets = await _petService.loadPets(widget.user.email);
    final readIds = await _petService.loadReadUpdateIds(widget.user.email);
    if (!mounted) {
      return;
    }
    setState(() {
      _pets = pets;
      _readUpdateIds = readIds;
      _isLoading = false;
    });
  }

  Future<void> _openAddPetSheet() async {
    final created = await showModalBottomSheet<PetProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddPetSheet(),
    );
    if (created == null || !mounted) {
      return;
    }

    final updated = await _petService.addPet(
      email: widget.user.email,
      pet: created,
    );
    if (!mounted) {
      return;
    }
    setState(() => _pets = updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${created.name} added to your pets!')),
      );
  }

  Future<void> _removePet(PetProfile pet) async {
    final updated = await _petService.removePet(
      email: widget.user.email,
      petId: pet.id,
    );
    if (!mounted) {
      return;
    }
    setState(() => _pets = updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${pet.name} removed from your pets.')),
      );
  }

  Future<void> _openEmergencyGuide(EmergencyGuide guide) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EmergencyGuideSheet(guide: guide),
    );
  }

  Future<void> _openSafetyUpdate(SafetyUpdate update) async {
    if (!_readUpdateIds.contains(update.id)) {
      final updatedRead = await _petService.markUpdateRead(
        email: widget.user.email,
        updateId: update.id,
      );
      if (mounted) {
        setState(() => _readUpdateIds = updatedRead);
      }
    }

    if (!mounted) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _SafetyUpdateSheet(update: update),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildHomeTab(context),
      _buildPetsTab(context),
      _buildEmergencyTab(context),
      _buildSafetyTab(context),
    ];

    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(index: _selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets_rounded),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety_rounded),
            label: 'Emergency',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded),
            label: 'Safety',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      key: const Key('dashboard_home_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppTheme.primaryCoral,
              child: Text(
                _initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, $_firstName!',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _displayName,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('dashboard_sign_out_button'),
              tooltip: 'Sign out',
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildHeroCard(context),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Registered Pets',
          actionLabel: 'Manage',
          onAction: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 10),
        if (_pets.isEmpty)
          _EmptyPetsCard(onAddPet: _openAddPetSheet)
        else
          ..._pets.take(2).map(
                (pet) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PetCard(
                    pet: pet,
                    onRemove: () => _removePet(pet),
                  ),
                ),
              ),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Emergency Guides',
          actionLabel: 'View all',
          onAction: () => setState(() => _selectedTab = 2),
        ),
        const SizedBox(height: 10),
        ...PetReadyContent.emergencyGuides.take(2).map(
              (guide) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _EmergencyGuideCard(
                  guide: guide,
                  onTap: () => _openEmergencyGuide(guide),
                ),
              ),
            ),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Safety Updates',
          actionLabel: 'View all',
          onAction: () => setState(() => _selectedTab = 3),
        ),
        const SizedBox(height: 10),
        ...PetReadyContent.safetyUpdates.take(2).map(
              (update) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SafetyUpdateCard(
                  update: update,
                  isRead: _readUpdateIds.contains(update.id),
                  onTap: () => _openSafetyUpdate(update),
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryCoral, Color(0xFFC8553D)],
        ),
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryCoral.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PETREADY DASHBOARD',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Welcome back, $_displayName',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.user.email,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _MetricTile(
                value: '${_pets.length}',
                label: 'Pets',
              ),
              const SizedBox(width: 10),
              _MetricTile(
                value: '${PetReadyContent.emergencyGuides.length}',
                label: 'Guides',
              ),
              const SizedBox(width: 10),
              _MetricTile(
                value: '$_unreadSafetyCount',
                label: 'Unread',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPetsTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      key: const Key('dashboard_pets_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registered Pets',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${_pets.length} pet${_pets.length == 1 ? '' : 's'} linked to $_firstName',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('add_pet_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
              ),
              onPressed: _openAddPetSheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add pet'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_pets.isEmpty)
          _EmptyPetsCard(onAddPet: _openAddPetSheet)
        else
          ..._pets.map(
            (pet) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PetCard(
                pet: pet,
                onRemove: () => _removePet(pet),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmergencyTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      key: const Key('dashboard_emergency_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Emergency Guides',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Quick first-aid reference while contacting your vet.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.errorContainer.withValues(alpha: 0.72),
            borderRadius: const BorderRadius.all(Radius.circular(18)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'These guides support first aid only. For severe distress, head to the nearest emergency vet clinic immediately.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...PetReadyContent.emergencyGuides.map(
          (guide) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _EmergencyGuideCard(
              guide: guide,
              onTap: () => _openEmergencyGuide(guide),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final filtered = _safetyFilter == null
        ? PetReadyContent.safetyUpdates
        : PetReadyContent.safetyUpdates
            .where((update) => update.severity == _safetyFilter)
            .toList();

    return ListView(
      key: const Key('dashboard_safety_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Safety Updates',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Curated seasonal advisories and wellness reminders.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _safetyFilter == null,
              onSelected: (_) => setState(() => _safetyFilter = null),
            ),
            ChoiceChip(
              label: const Text('High'),
              selected: _safetyFilter == AlertSeverity.high,
              onSelected: (_) =>
                  setState(() => _safetyFilter = AlertSeverity.high),
            ),
            ChoiceChip(
              label: const Text('Moderate'),
              selected: _safetyFilter == AlertSeverity.moderate,
              onSelected: (_) =>
                  setState(() => _safetyFilter = AlertSeverity.moderate),
            ),
            ChoiceChip(
              label: const Text('Info'),
              selected: _safetyFilter == AlertSeverity.info,
              onSelected: (_) =>
                  setState(() => _safetyFilter = AlertSeverity.info),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...filtered.map(
          (update) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SafetyUpdateCard(
              update: update,
              isRead: _readUpdateIds.contains(update.id),
              onTap: () => _openSafetyUpdate(update),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: const BorderRadius.all(Radius.circular(14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _EmptyPetsCard extends StatelessWidget {
  const _EmptyPetsCard({required this.onAddPet});

  final VoidCallback onAddPet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              Icons.pets_outlined,
              size: 36,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              'No pets registered yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your companion to keep health and safety details handy.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: onAddPet,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Register a pet'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({
    required this.pet,
    required this.onRemove,
  });

  final PetProfile pet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badgeColor = pet.species == PetSpecies.cat
        ? AppTheme.secondaryTeal
        : AppTheme.primaryCoral;

    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: const BorderRadius.all(Radius.circular(14)),
              ),
              child: Icon(Icons.pets_rounded, color: badgeColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          pet.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (pet.isVaccinated
                                  ? AppTheme.secondaryTeal
                                  : colors.outline)
                              .withValues(alpha: 0.14),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(999)),
                        ),
                        child: Text(
                          pet.isVaccinated ? 'Vaccinated' : 'Due',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: pet.isVaccinated
                                ? AppTheme.secondaryTeal
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${pet.breed} • ${pet.ageLabel} • ${pet.weightKg.toStringAsFixed(1)} kg',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove ${pet.name}',
              onPressed: onRemove,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyGuideCard extends StatelessWidget {
  const _EmergencyGuideCard({
    required this.guide,
    required this.onTap,
  });

  final EmergencyGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = guide.severity == AlertSeverity.high
        ? colors.error
        : AppTheme.primaryCoral;

    return Card(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                ),
                child: Icon(Icons.health_and_safety_rounded, color: accent),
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
                            guide.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          guide.responseTime,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      guide.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyUpdateCard extends StatelessWidget {
  const _SafetyUpdateCard({
    required this.update,
    required this.isRead,
    required this.onTap,
  });

  final SafetyUpdate update;
  final bool isRead;
  final VoidCallback onTap;

  Color _accent(ColorScheme colors) {
    switch (update.severity) {
      case AlertSeverity.high:
        return colors.error;
      case AlertSeverity.moderate:
        return AppTheme.primaryCoral;
      case AlertSeverity.info:
        return AppTheme.secondaryTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = _accent(colors);

    return Card(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Icon(Icons.shield_rounded, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            update.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight:
                                  isRead ? FontWeight.w600 : FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${update.category} • ${update.dateLabel}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      update.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyGuideSheet extends StatelessWidget {
  const _EmergencyGuideSheet({required this.guide});

  final EmergencyGuide guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              guide.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              guide.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'What to do',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.secondaryTeal,
              ),
            ),
            const SizedBox(height: 8),
            ...guide.steps.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: AppTheme.secondaryTeal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(step)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'What to avoid',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.error,
              ),
            ),
            const SizedBox(height: 8),
            ...guide.avoid.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: colors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyUpdateSheet extends StatelessWidget {
  const _SafetyUpdateSheet({required this.update});

  final SafetyUpdate update;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${update.category.toUpperCase()} • ${update.dateLabel.toUpperCase()}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.secondaryTeal,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            update.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            update.summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.secondaryTeal.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.all(Radius.circular(14)),
            ),
            child: Text(
              update.recommendation,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPetSheet extends StatefulWidget {
  const _AddPetSheet();

  @override
  State<_AddPetSheet> createState() => _AddPetSheetState();
}

class _AddPetSheetState extends State<_AddPetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();

  PetSpecies _species = PetSpecies.dog;
  bool _isVaccinated = true;

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final parsedWeight =
        double.tryParse(_weightController.text.trim()) ?? 0.0;
    final pet = PetProfile(
      id: 'pet_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      species: _species,
      breed: _breedController.text.trim(),
      ageLabel: _ageController.text.trim(),
      weightKg: parsedWeight,
      isVaccinated: _isVaccinated,
    );
    Navigator.of(context).pop(pet);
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
                'Register a pet',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: PetSpecies.values.map((species) {
                  return ChoiceChip(
                    label: Text(species.label),
                    selected: _species == species,
                    onSelected: (_) => setState(() => _species = species),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('pet_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter your pet\'s name.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Pet name',
                  hintText: 'Luna',
                  prefixIcon: Icon(Icons.pets_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('pet_breed_field'),
                controller: _breedController,
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter the breed.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Breed',
                  hintText: 'Beagle',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('pet_age_field'),
                      controller: _ageController,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Required'
                              : null,
                      decoration: const InputDecoration(
                        labelText: 'Age',
                        hintText: '2 yrs',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      key: const Key('pet_weight_field'),
                      controller: _weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Enter valid kg';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        hintText: '8.5',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Vaccinations up to date'),
                value: _isVaccinated,
                onChanged: (value) => setState(() => _isVaccinated = value),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('save_pet_button'),
                onPressed: _save,
                child: const Text('Save pet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
