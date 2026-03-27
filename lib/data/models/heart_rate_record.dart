class HeartRateRecordModel {
  const HeartRateRecordModel({
    required this.id,
    required this.timestampMs,
    required this.bpm,
  });

  final String id;
  final int timestampMs;
  final int bpm;

  factory HeartRateRecordModel.fromMap(Map<String, Object?> map) {
    return HeartRateRecordModel(
      id: map['id']! as String,
      timestampMs: map['ts']! as int,
      bpm: map['bpm']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{'id': id, 'ts': timestampMs, 'bpm': bpm};
  }
}
