enum DisasterAlertType {
  flood('Flood'),
  fire('Fire / Smoke'),
  earthquake('Earthquake'),
  heatwave('Heatwave'),
  cyclone('Storm / Cyclone'),
  airQuality('Air Quality');

  const DisasterAlertType(this.label);

  final String label;
}

enum AlertLevel {
  warning('Warning'),
  watch('Watch'),
  advisory('Advisory');

  const AlertLevel(this.label);

  final String label;
}

class DisasterAlert {
  const DisasterAlert({
    required this.id,
    required this.title,
    required this.type,
    required this.level,
    required this.area,
    required this.issuedLabel,
    required this.summary,
    required this.actions,
    this.linkedGuideKey = '',
  });

  final String id;
  final String title;
  final DisasterAlertType type;
  final AlertLevel level;
  final String area;
  final String issuedLabel;
  final String summary;
  final List<String> actions;
  final String linkedGuideKey;
}

abstract final class DisasterAlertDefaults {
  /// Clearly labeled sample alerts so users can preview disaster warnings and
  /// test acknowledgment workflows offline. Replace with a live weather/alert
  /// API before production deployment.
  static const List<DisasterAlert> sampleAlerts = [
    DisasterAlert(
      id: 'alert_flood_warning',
      title: 'Heavy Rainfall & Flash Flood Warning (Sample)',
      type: DisasterAlertType.flood,
      level: AlertLevel.warning,
      area: 'Low-lying zones & riverbanks',
      issuedLabel: 'Sample • Active now',
      summary:
          'Persistent heavy rain may cause localized waterlogging and rapid runoff near drains and basements.',
      actions: [
        'Move all pets, food bins, and carriers indoors to an elevated room.',
        'Do not let pets wade in or drink standing floodwater.',
        'Keep waterproof vaccination records and go-bag ready by the exit.',
      ],
      linkedGuideKey: 'screen_flood',
    ),
    DisasterAlert(
      id: 'alert_heatwave_warning',
      title: 'Severe Heatwave Warning (Sample)',
      type: DisasterAlertType.heatwave,
      level: AlertLevel.warning,
      area: 'Urban & inland areas',
      issuedLabel: 'Sample • 11 AM - 4 PM',
      summary:
          'Peak afternoon temperatures and hot pavement create a high risk of paw burns and pet heatstroke.',
      actions: [
        'Walk dogs early morning or after sunset only.',
        'Keep shaded rest areas and fresh cool drinking water available.',
        'Watch for heavy panting, bright red gums, or sudden lethargy.',
      ],
      linkedGuideKey: 'guide_heatstroke',
    ),
    DisasterAlert(
      id: 'alert_cyclone_watch',
      title: 'Strong Wind & Thunderstorm Watch (Sample)',
      type: DisasterAlertType.cyclone,
      level: AlertLevel.watch,
      area: 'Metro & coastal corridors',
      issuedLabel: 'Sample • Next 24 hrs',
      summary:
          'Gusty winds, lightning, and possible power outages expected; frightened pets may attempt to bolt.',
      actions: [
        'Verify collars and ID tags fit snugly before storms arrive.',
        'Close off hiding spaces and prepare a calm interior safe room.',
        'Freeze backup water bottles in case electricity is interrupted.',
      ],
      linkedGuideKey: 'screen_evac',
    ),
    DisasterAlert(
      id: 'alert_smoke_advisory',
      title: 'Smoke & Poor Air Quality Advisory (Sample)',
      type: DisasterAlertType.fire,
      level: AlertLevel.advisory,
      area: 'Downwind neighborhoods',
      issuedLabel: 'Sample • Today',
      summary:
          'Elevated smoke particulates may irritate airways in birds, flat-faced breeds, senior pets, and cats.',
      actions: [
        'Keep windows closed and shorten outdoor potty breaks.',
        'Avoid strenuous play outdoors until air quality improves.',
        'Monitor closely for coughing, wheezing, or watery eyes.',
      ],
      linkedGuideKey: 'screen_fire',
    ),
    DisasterAlert(
      id: 'alert_aftershock_advisory',
      title: 'Tremor & Aftershock Preparedness Advisory (Sample)',
      type: DisasterAlertType.earthquake,
      level: AlertLevel.advisory,
      area: 'Regional seismic zone',
      issuedLabel: 'Sample • Ongoing',
      summary:
          'Keep exit routes unobstructed and review your household Drop, Cover & Hold On plan with family members.',
      actions: [
        'Keep pet carriers and sturdy shoes near your primary doorway.',
        'Ensure tall shelves and chemical cabinets remain latched.',
        'Check walkways for broken glass before letting pets roam.',
      ],
      linkedGuideKey: 'screen_earthquake',
    ),
  ];
}
