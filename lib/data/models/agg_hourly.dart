class AggHourly {
  const AggHourly({
    required this.date,
    required this.hour,
    required this.steps,
    required this.hrAvg,
    required this.hrP95,
  });

  final String date;
  final int hour;
  final int steps;
  final int? hrAvg;
  final int? hrP95;
}
