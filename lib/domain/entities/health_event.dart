enum HealthEventType { steps, heartRate }

class HealthEvent {
  const HealthEvent._({
    required this.id,
    required this.type,
    required this.timestampMs,
    required this.value,
  });

  factory HealthEvent.steps({
    required String id,
    required int timestampMs,
    required int value,
  }) {
    return HealthEvent._(
      id: id,
      type: HealthEventType.steps,
      timestampMs: timestampMs,
      value: value,
    );
  }

  factory HealthEvent.heartRate({
    required String id,
    required int timestampMs,
    required int value,
  }) {
    return HealthEvent._(
      id: id,
      type: HealthEventType.heartRate,
      timestampMs: timestampMs,
      value: value,
    );
  }

  final String id;
  final HealthEventType type;
  final int timestampMs;
  final int value;
}
