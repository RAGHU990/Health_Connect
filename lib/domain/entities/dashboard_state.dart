import '../../core/utils/decimation_utils.dart';

class DashboardState {
  const DashboardState({
    required this.stepPoints,
    required this.heartRatePoints,
    required this.currentSteps,
    required this.currentHeartRate,
    required this.hrMinBpm,
    required this.hrMaxBpm,
    required this.updateCount,
    required this.movingAverageEnabled,
    required this.lastUpdated,
  });

  factory DashboardState.initial() {
    return const DashboardState(
      stepPoints: <ChartPoint>[],
      heartRatePoints: <ChartPoint>[],
      currentSteps: 0,
      currentHeartRate: 0,
      hrMinBpm: 50,
      hrMaxBpm: 160,
      updateCount: 0,
      movingAverageEnabled: false,
      lastUpdated: null,
    );
  }

  final List<ChartPoint> stepPoints;
  final List<ChartPoint> heartRatePoints;
  final int currentSteps;
  final int currentHeartRate;
  final int hrMinBpm;
  final int hrMaxBpm;
  final int updateCount;
  final bool movingAverageEnabled;
  final DateTime? lastUpdated;

  DashboardState copyWith({
    List<ChartPoint>? stepPoints,
    List<ChartPoint>? heartRatePoints,
    int? currentSteps,
    int? currentHeartRate,
    int? hrMinBpm,
    int? hrMaxBpm,
    int? updateCount,
    bool? movingAverageEnabled,
    DateTime? lastUpdated,
  }) {
    return DashboardState(
      stepPoints: stepPoints ?? this.stepPoints,
      heartRatePoints: heartRatePoints ?? this.heartRatePoints,
      currentSteps: currentSteps ?? this.currentSteps,
      currentHeartRate: currentHeartRate ?? this.currentHeartRate,
      hrMinBpm: hrMinBpm ?? this.hrMinBpm,
      hrMaxBpm: hrMaxBpm ?? this.hrMaxBpm,
      updateCount: updateCount ?? this.updateCount,
      movingAverageEnabled: movingAverageEnabled ?? this.movingAverageEnabled,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
