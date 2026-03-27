import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../../core/utils/decimation_utils.dart';
import '../../domain/entities/health_event.dart';
import '../models/heart_rate_record.dart';
import '../models/steps_record.dart';
import '../sources/health_source_interface.dart';
import 'local_db_repository.dart';

class HealthRepository {
  HealthRepository({
    required HealthSourceInterface source,
    required LocalDbRepository dbRepository,
  })  : _source = source,
        _dbRepository = dbRepository {
    _stepsSubscription = _source.stepsStream.listen(_onSteps);
    _heartRateSubscription = _source.heartRateStream.listen(_onHeartRate);
  }

  final HealthSourceInterface _source;
  final LocalDbRepository _dbRepository;
  final StreamController<HealthEvent> _controller =
      StreamController<HealthEvent>.broadcast();

  StreamSubscription<StepsEvent>? _stepsSubscription;
  StreamSubscription<HeartRateEvent>? _heartRateSubscription;
  final Set<String> _seenIds = <String>{};
  bool _isDisposed = false;

  Stream<HealthEvent> get events => _controller.stream;

  Future<void> _onSteps(StepsEvent event) async {
    if (_isDisposed) {
      return;
    }
    if (!_seenIds.add(event.id)) {
      return;
    }
    _resetSeenIdsIfNeeded();
    await _dbRepository.insertSteps(event.id, event.timestampMs, event.count);
    if (_isDisposed || _controller.isClosed) {
      return;
    }
    _controller.add(
      HealthEvent.steps(
        id: event.id,
        timestampMs: event.timestampMs,
        value: event.count,
      ),
    );
  }

  Future<void> _onHeartRate(HeartRateEvent event) async {
    if (_isDisposed) {
      return;
    }
    if (!_seenIds.add(event.id)) {
      return;
    }
    _resetSeenIdsIfNeeded();
    await _dbRepository.insertHr(event.id, event.timestampMs, event.bpm);
    if (_isDisposed || _controller.isClosed) {
      return;
    }
    _controller.add(
      HealthEvent.heartRate(
        id: event.id,
        timestampMs: event.timestampMs,
        value: event.bpm,
      ),
    );
  }

  Future<List<StepsRecordModel>> getStepsRecords({
    int minutes = AppConstants.stepsWindowMinutes,
  }) async {
    final List<Map<String, Object?>> raw = await _dbRepository.getRecentSteps(
      minutes,
    );
    return raw.map(StepsRecordModel.fromMap).toList();
  }

  Future<List<HeartRateRecordModel>> getHeartRateRecords({
    int minutes = AppConstants.heartRateWindowMinutes,
  }) async {
    final List<Map<String, Object?>> raw = await _dbRepository.getRecentHr(
      minutes,
    );
    return raw.map(HeartRateRecordModel.fromMap).toList();
  }

  Future<List<ChartPoint>> getStepChartData({
    int minutes = AppConstants.stepsWindowMinutes,
  }) async {
    final List<StepsRecordModel> items =
        await getStepsRecords(minutes: minutes);
    return items
        .map((StepsRecordModel item) =>
            ChartPoint(item.timestampMs.toDouble(), item.count.toDouble()))
        .toList();
  }

  Future<List<ChartPoint>> getHeartRateChartData({
    int minutes = AppConstants.heartRateWindowMinutes,
  }) async {
    final List<HeartRateRecordModel> items =
        await getHeartRateRecords(minutes: minutes);
    return items
        .map((HeartRateRecordModel item) =>
            ChartPoint(item.timestampMs.toDouble(), item.bpm.toDouble()))
        .toList();
  }

  void _resetSeenIdsIfNeeded() {
    if (_seenIds.length > AppConstants.seenIdsCap) {
      _seenIds.clear();
    }
  }

  Future<void> dispose() async {
    _isDisposed = true;
    await _stepsSubscription?.cancel();
    await _heartRateSubscription?.cancel();
    await _controller.close();
  }
}
