class StepsRecordModel {
  const StepsRecordModel({
    required this.id,
    required this.timestampMs,
    required this.count,
  });

  final String id;
  final int timestampMs;
  final int count;

  factory StepsRecordModel.fromMap(Map<String, Object?> map) {
    return StepsRecordModel(
      id: map['id']! as String,
      timestampMs: map['ts']! as int,
      count: map['count']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{'id': id, 'ts': timestampMs, 'count': count};
  }
}
