import 'package:material_ui/material_ui.dart';

import '../models/flood_safety_content.dart';
import '../theme/app_theme.dart';

class FloodSafetyScreen extends StatefulWidget {
  const FloodSafetyScreen({
    super.key,
    this.onOpenChecklist,
    this.onOpenEvacuationPlanner,
  });

  final VoidCallback? onOpenChecklist;
  final VoidCallback? onOpenEvacuationPlanner;

  @override
  State<FloodSafetyScreen> createState() => _FloodSafetyScreenState();
}

class _FloodSafetyScreenState extends State<FloodSafetyScreen> {
  FloodPhase _selectedPhase = FloodPhase.before;

  FloodSafetyPhaseGuide get _activeGuide {
    return FloodSafetyContent.phaseGuides.firstWhere(
      (guide) => guide.phase == _selectedPhase,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final guide = _activeGuide;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flood Safety for Pets'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('flood_safety_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A5F7A), Color(0xFF133B5C)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.water_drop_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'FLOOD SAFETY GUIDE',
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
                    'Keep every pet dry, contained & off floodwater',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Never leave pets tethered outdoors or behind during rising water. Follow the Before, During, and After steps below.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: FloodPhase.values.map((phase) {
                return ChoiceChip(
                  key: Key('flood_phase_${phase.name}'),
                  label: Text('${phase.label} Flood'),
                  selected: _selectedPhase == phase,
                  onSelected: (_) => setState(() => _selectedPhase = phase),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Card(
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.headline,
                      key: const Key('flood_phase_headline'),
                      style: theme.textTheme.titleLarge?.copyWith(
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
                    const SizedBox(height: 16),
                    Text(
                      'WHAT TO DO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.secondaryTeal,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...guide.doSteps.map(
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
                      'WHAT TO AVOID',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.error,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...guide.avoidSteps.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.cancel_outlined,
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
            ),
            const SizedBox(height: 18),
            Text(
              'Species-Specific Safety Tips',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...FloodSafetyContent.speciesGuidance.map(
              (group) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.pets_rounded,
                              size: 18,
                              color: AppTheme.primaryCoral,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              group.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...group.tips.map(
                          (tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('•  '),
                                Expanded(child: Text(tip)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.errorContainer.withValues(alpha: 0.72),
                borderRadius: const BorderRadius.all(Radius.circular(18)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.emergency_outlined,
                        color: colors.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'See a Vet Immediately If You Notice',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...FloodSafetyContent.emergencyWarningSigns.map(
                    (sign) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: colors.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              sign,
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.onOpenChecklist != null ||
                widget.onOpenEvacuationPlanner != null) ...[
              const SizedBox(height: 18),
              Text(
                'Take Action',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (widget.onOpenChecklist != null)
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('flood_open_checklist_button'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: widget.onOpenChecklist,
                        icon: const Icon(Icons.checklist_rounded, size: 18),
                        label: const Text('Checklist'),
                      ),
                    ),
                  if (widget.onOpenChecklist != null &&
                      widget.onOpenEvacuationPlanner != null)
                    const SizedBox(width: 10),
                  if (widget.onOpenEvacuationPlanner != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('flood_open_planner_button'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: widget.onOpenEvacuationPlanner,
                        icon: const Icon(
                          Icons.directions_run_rounded,
                          size: 18,
                        ),
                        label: const Text('Evac Plan'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
