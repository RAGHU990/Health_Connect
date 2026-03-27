class AggDaily {
  const AggDaily({
    required this.date,
    required this.steps,
    required this.zone2Mins,
    required this.activeMins,
    required this.hitTarget,
  });

  final String date;
  final int steps;
  final int zone2Mins;
  final int activeMins;
  final bool hitTarget;
}
