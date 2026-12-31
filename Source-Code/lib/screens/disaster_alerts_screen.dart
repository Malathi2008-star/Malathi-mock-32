import 'package:material_ui/material_ui.dart';

import '../models/disaster_alert.dart';
import '../theme/app_theme.dart';

class DisasterAlertsScreen extends StatefulWidget {
  const DisasterAlertsScreen({
    super.key,
    required this.initialAcknowledgedIds,
    required this.onToggleAcknowledge,
    this.onOpenLinkedGuide,
  });

  final Set<String> initialAcknowledgedIds;
  final Future<Set<String>> Function(String alertId) onToggleAcknowledge;
  final ValueChanged<String>? onOpenLinkedGuide;

  @override
  State<DisasterAlertsScreen> createState() => _DisasterAlertsScreenState();
}

class _DisasterAlertsScreenState extends State<DisasterAlertsScreen> {
  late Set<String> _acknowledgedIds;
  AlertLevel? _levelFilter;
  DisasterAlertType? _typeFilter;
  bool _onlyUnacknowledged = false;

  @override
  void initState() {
    super.initState();
    _acknowledgedIds = Set<String>.from(widget.initialAcknowledgedIds);
  }

  List<DisasterAlert> get _filteredAlerts {
    return DisasterAlertDefaults.sampleAlerts.where((alert) {
      if (_levelFilter != null && alert.level != _levelFilter) {
        return false;
      }
      if (_typeFilter != null && alert.type != _typeFilter) {
        return false;
      }
      if (_onlyUnacknowledged && _acknowledgedIds.contains(alert.id)) {
        return false;
      }
      return true;
    }).toList();
  }

  int get _warningCount => DisasterAlertDefaults.sampleAlerts
      .where((a) => a.level == AlertLevel.warning)
      .length;

  int get _activeCount => DisasterAlertDefaults.sampleAlerts
      .where((a) => !_acknowledgedIds.contains(a.id))
      .length;

  Color _colorForLevel(AlertLevel level, ColorScheme colors) {
    switch (level) {
      case AlertLevel.warning:
        return colors.error;
      case AlertLevel.watch:
        return AppTheme.primaryCoral;
      case AlertLevel.advisory:
        return const Color(0xFF1A5F7A);
    }
  }

  IconData _iconForType(DisasterAlertType type) {
    switch (type) {
      case DisasterAlertType.flood:
        return Icons.water_drop_rounded;
      case DisasterAlertType.fire:
        return Icons.local_fire_department_rounded;
      case DisasterAlertType.earthquake:
        return Icons.vibration_rounded;
      case DisasterAlertType.heatwave:
        return Icons.wb_sunny_rounded;
      case DisasterAlertType.cyclone:
        return Icons.thunderstorm_rounded;
      case DisasterAlertType.airQuality:
        return Icons.air_rounded;
    }
  }

  Future<void> _toggleAcknowledge(DisasterAlert alert) async {
    final updated = await widget.onToggleAcknowledge(alert.id);
    if (!mounted) {
      return;
    }
    setState(() => _acknowledgedIds = Set<String>.from(updated));
  }

  Future<void> _openAlertDetail(DisasterAlert alert) async {
    final isAck = _acknowledgedIds.contains(alert.id);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final colors = theme.colorScheme;
        final accent = _colorForLevel(alert.level, colors);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _AlertBadge(
                      label: alert.level.label.toUpperCase(),
                      color: accent,
                    ),
                    _AlertBadge(
                      label: alert.type.label,
                      color: AppTheme.secondaryTeal,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  alert.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${alert.area} • ${alert.issuedLabel}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(alert.summary),
                const SizedBox(height: 16),
                Text(
                  'Immediate pet actions',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.secondaryTeal,
                  ),
                ),
                const SizedBox(height: 8),
                ...alert.actions.map(
                  (action) => Padding(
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
                        Expanded(child: Text(action)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (alert.linkedGuideKey.isNotEmpty &&
                    widget.onOpenLinkedGuide != null) ...[
                  FilledButton.icon(
                    key: const Key('alert_open_guide_button'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      widget.onOpenLinkedGuide!(alert.linkedGuideKey);
                    },
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Open safety guide'),
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _toggleAcknowledge(alert);
                  },
                  icon: Icon(
                    isAck
                        ? Icons.notifications_active_outlined
                        : Icons.done_all_rounded,
                  ),
                  label: Text(
                    isAck ? 'Mark as active again' : 'Mark as reviewed',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _clearFilters() {
    setState(() {
      _levelFilter = null;
      _typeFilter = null;
      _onlyUnacknowledged = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final alerts = _filteredAlerts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Disaster Alerts & Warnings'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('disaster_alerts_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFB33939), Color(0xFF7A1F1F)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'DISASTER ALERTS BOARD',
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
                  Text(
                    '$_activeCount unreviewed alert${_activeCount == 1 ? '' : 's'} • $_warningCount critical warning${_warningCount == 1 ? '' : 's'}',
                    key: const Key('alerts_summary_headline'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Entries marked (Sample) are offline reference alerts for readiness practice — verify official local advisories during severe weather.',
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
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  key: const Key('alert_level_all'),
                  label: const Text('All levels'),
                  selected: _levelFilter == null,
                  onSelected: (_) => setState(() => _levelFilter = null),
                ),
                ...AlertLevel.values.map(
                  (level) => ChoiceChip(
                    key: Key('alert_level_${level.name}'),
                    label: Text(level.label),
                    selected: _levelFilter == level,
                    onSelected: (_) => setState(
                      () => _levelFilter = _levelFilter == level ? null : level,
                    ),
                  ),
                ),
                FilterChip(
                  key: const Key('alert_filter_unreviewed'),
                  label: const Text('Unreviewed'),
                  selected: _onlyUnacknowledged,
                  onSelected: (value) =>
                      setState(() => _onlyUnacknowledged = value),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All hazards'),
                    selected: _typeFilter == null,
                    onSelected: (_) => setState(() => _typeFilter = null),
                  ),
                  ...DisasterAlertType.values.map(
                    (type) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        key: Key('alert_type_${type.name}'),
                        label: Text(type.label),
                        selected: _typeFilter == type,
                        onSelected: (_) => setState(
                          () => _typeFilter = _typeFilter == type ? null : type,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (alerts.isEmpty)
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 36,
                        color: AppTheme.secondaryTeal,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No matching alerts',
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
              ...alerts.map((alert) {
                final isAck = _acknowledgedIds.contains(alert.id);
                final accent = _colorForLevel(alert.level, colors);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('alert_card_${alert.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      side: !isAck && alert.level == AlertLevel.warning
                          ? BorderSide(color: accent, width: 1.4)
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      onTap: () => _openAlertDetail(alert),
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
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(14),
                                    ),
                                  ),
                                  child: Icon(
                                    _iconForType(alert.type),
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          if (!isAck)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: accent,
                                              ),
                                            ),
                                          _AlertBadge(
                                            label:
                                                alert.level.label.toUpperCase(),
                                            color: accent,
                                          ),
                                          _AlertBadge(
                                            label: alert.type.label,
                                            color: AppTheme.secondaryTeal,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        alert.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: isAck
                                                  ? FontWeight.w600
                                                  : FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${alert.area} • ${alert.issuedLabel}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              alert.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                TextButton.icon(
                                  key: Key('ack_alert_${alert.id}'),
                                  onPressed: () => _toggleAcknowledge(alert),
                                  icon: Icon(
                                    isAck
                                        ? Icons.check_circle_rounded
                                        : Icons.done_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isAck ? 'Reviewed' : 'Mark reviewed',
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () => _openAlertDetail(alert),
                                  child: const Text('Actions'),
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

class _AlertBadge extends StatelessWidget {
  const _AlertBadge({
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
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
