import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import 'health_source_interface.dart';

class HealthConnectSource implements HealthSourceInterface {
  HealthConnectSource() {
    _subscription = _channel.receiveBroadcastStream().listen(
          _handleEvent,
          onError: _handleError,
        );
  }

  static const EventChannel _channel =
      EventChannel(AppConstants.healthEventChannelName);

  final StreamController<StepsEvent> _stepsController =
      StreamController<StepsEvent>.broadcast();
  final StreamController<HeartRateEvent> _heartRateController =
      StreamController<HeartRateEvent>.broadcast();
  final Set<String> _seenIds = <String>{};
  StreamSubscription<dynamic>? _subscription;

  void _handleEvent(dynamic raw) {
    final Map<String, dynamic> map = Map<String, dynamic>.from(raw as Map);
    final String id = map['id'] as String;
    if (!_seenIds.add(id)) {
      return;
    }
    if (_seenIds.length > AppConstants.seenIdsCap) {
      _seenIds.clear();
    }

    final String type = map['type'] as String;
    final int timestampMs = map['ts'] as int;
    if (type == 'steps') {
      _stepsController.add(
        StepsEvent(
          id: id,
          timestampMs: timestampMs,
          count: map['count'] as int,
        ),
      );
    } else if (type == 'heart_rate') {
      _heartRateController.add(
        HeartRateEvent(
          id: id,
          timestampMs: timestampMs,
          bpm: map['bpm'] as int,
        ),
      );
    }
  }

  void _handleError(Object error) {
    debugPrint('HealthConnectSource stream error: $error');
  }

  @override
  Stream<StepsEvent> get stepsStream => _stepsController.stream;

  @override
  Stream<HeartRateEvent> get heartRateStream => _heartRateController.stream;

  @override
  void dispose() {
    _subscription?.cancel();
    _stepsController.close();
    _heartRateController.close();
  }
}
