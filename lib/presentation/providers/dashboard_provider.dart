import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/decimation_utils.dart';
import '../../data/repositories/health_repository.dart';
import '../../domain/entities/dashboard_state.dart';
import '../../domain/entities/health_event.dart';
import '../../domain/usecases/get_hr_chart_data.dart';
import '../../domain/usecases/get_steps_chart_data.dart';
import '../../domain/usecases/subscribe_to_health_updates.dart';
import 'health_provider.dart';

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier(this._repository) : super(DashboardState.initial()) {
    _stepsUseCase = GetStepsChartData(_repository);
    _heartRateUseCase = GetHrChartData(_repository);
    _subscription =
        SubscribeToHealthUpdates(_repository)().listen(_handleRealtimeEvent);
    unawaited(refresh());
  }

  final HealthRepository _repository;
  late final GetStepsChartData _stepsUseCase;
  late final GetHrChartData _heartRateUseCase;
  StreamSubscription<HealthEvent>? _subscription;

  Future<void> refresh() async {
    final List<ChartPoint> rawStepPoints = await _stepsUseCase(
      minutes: AppConstants.stepsWindowMinutes,
    );
    final List<ChartPoint> rawHeartRatePoints = await _heartRateUseCase(
      minutes: AppConstants.heartRateWindowMinutes,
    );

    final List<ChartPoint> steps =
        bucketAverage(rawStepPoints, AppConstants.stepsBuckets);
    List<ChartPoint> heartRate = decimateLTTB(
      rawHeartRatePoints,
      AppConstants.heartRateMaxPoints,
    );

    if (state.movingAverageEnabled) {
      heartRate = _applyMovingAverage(heartRate, window: 5);
    }

    final int currentSteps =
        rawStepPoints.isEmpty ? 0 : rawStepPoints.last.y.round();
    final int currentHeartRate =
        rawHeartRatePoints.isEmpty ? 0 : rawHeartRatePoints.last.y.round();
    final Iterable<double> hrValues = heartRate.isEmpty
        ? <double>[50, 160]
        : heartRate.map((ChartPoint point) => point.y);

    state = state.copyWith(
      stepPoints: steps,
      heartRatePoints: heartRate,
      currentSteps: currentSteps,
      currentHeartRate: currentHeartRate,
      hrMinBpm: hrValues.reduce(min).floor(),
      hrMaxBpm: hrValues.reduce(max).ceil(),
      updateCount: state.updateCount + 1,
      lastUpdated: DateTime.now(),
    );
  }

  void toggleMovingAverage(bool enabled) {
    state = state.copyWith(movingAverageEnabled: enabled);
    unawaited(refresh());
  }

  Future<void> _handleRealtimeEvent(HealthEvent event) async {
    await refresh();
  }

  List<ChartPoint> _applyMovingAverage(
    List<ChartPoint> points, {
    required int window,
  }) {
    if (points.length < window) {
      return points;
    }
    return List<ChartPoint>.generate(points.length, (int index) {
      final int start = max(0, index - (window ~/ 2));
      final int end = min(points.length, index + (window ~/ 2) + 1);
      double total = 0;
      for (int i = start; i < end; i++) {
        total += points[i].y;
      }
      return ChartPoint(points[index].x, total / (end - start));
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>(
  (ref) => DashboardNotifier(ref.watch(healthRepositoryProvider)),
);
