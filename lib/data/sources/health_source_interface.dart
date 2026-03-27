abstract class HealthSourceInterface {
  Stream<StepsEvent> get stepsStream;
  Stream<HeartRateEvent> get heartRateStream;
  void dispose();
}

class StepsEvent {
  const StepsEvent({
    required this.id,
    required this.timestampMs,
    required this.count,
  });

  final String id;
  final int timestampMs;
  final int count;
}

class HeartRateEvent {
  const HeartRateEvent({
    required this.id,
    required this.timestampMs,
    required this.bpm,
  });

  final String id;
  final int timestampMs;
  final int bpm;
}
