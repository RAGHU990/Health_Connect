import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'health_source_interface.dart';

class SimSource implements HealthSourceInterface {
  SimSource()
      : assert(kDebugMode, 'SimSource must never be created in release');

  static bool get isAvailable => kDebugMode;

  final StreamController<StepsEvent> _stepsController =
      StreamController<StepsEvent>.broadcast();
  final StreamController<HeartRateEvent> _heartRateController =
      StreamController<HeartRateEvent>.broadcast();
  final Random _random = Random(7);

  Timer? _timer;
  int _lastBpm = 72;
  int _idCounter = 0;

  void start() {
    assert(kDebugMode, 'SimSource.start() must not run in release.');
    _timer ??= Timer.periodic(const Duration(seconds: 3), (_) => _emit());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void injectGoldenDataset() {
    final int now = DateTime.now().millisecondsSinceEpoch;
    for (int index = 0; index < 36; index++) {
      final int timestamp = now - (35 - index) * 60000;
      final int stepBurst = 18 + (index % 6) * 7 + (index ~/ 9) * 4;
      _stepsController.add(
        StepsEvent(
          id: 'golden_steps_$index',
          timestampMs: timestamp,
          count: stepBurst,
        ),
      );
      _heartRateController.add(
        HeartRateEvent(
          id: 'golden_hr_$index',
          timestampMs: timestamp,
          bpm: 72 + ((index % 9) - 4) * 3 + (index ~/ 12) * 2,
        ),
      );
    }
  }

  void _emit() {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final int steps = 14 + _random.nextInt(42);
    _stepsController.add(
      StepsEvent(
        id: 'sim_steps_${_idCounter++}',
        timestampMs: now,
        count: steps,
      ),
    );

    _lastBpm = (_lastBpm + (_random.nextInt(7) - 3)).clamp(50, 160).toInt();
    _heartRateController.add(
      HeartRateEvent(
        id: 'sim_hr_${_idCounter++}',
        timestampMs: now,
        bpm: _lastBpm,
      ),
    );
  }

  @override
  Stream<StepsEvent> get stepsStream => _stepsController.stream;

  @override
  Stream<HeartRateEvent> get heartRateStream => _heartRateController.stream;

  @override
  void dispose() {
    stop();
    _stepsController.close();
    _heartRateController.close();
  }
}
