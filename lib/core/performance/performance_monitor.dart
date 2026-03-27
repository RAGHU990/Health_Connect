import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class PerformanceStats {
  const PerformanceStats({
    required this.avgBuildMs,
    required this.lastPaintMs,
    required this.fps,
  });

  final double avgBuildMs;
  final double lastPaintMs;
  final double fps;
}

class PerformanceMonitor extends StateNotifier<PerformanceStats> {
  PerformanceMonitor()
      : super(const PerformanceStats(avgBuildMs: 0, lastPaintMs: 0, fps: 60));

  final Queue<double> _buildTimes = Queue<double>();
  final Queue<double> _fpsSamples = Queue<double>();
  DateTime? _lastFrame;

  void recordBuildTime(double ms) {
    _buildTimes.add(ms);
    if (_buildTimes.length > 60) {
      _buildTimes.removeFirst();
    }
    state = PerformanceStats(
      avgBuildMs: _average(_buildTimes),
      lastPaintMs: state.lastPaintMs,
      fps: state.fps,
    );
  }

  void recordPaintTime(double ms) {
    final DateTime now = DateTime.now();
    if (_lastFrame != null) {
      final double elapsedMs =
          now.difference(_lastFrame!).inMicroseconds / 1000;
      if (elapsedMs > 0) {
        _fpsSamples.add(1000 / elapsedMs);
        if (_fpsSamples.length > 30) {
          _fpsSamples.removeFirst();
        }
      }
    }
    _lastFrame = now;
    state = PerformanceStats(
      avgBuildMs: _average(_buildTimes),
      lastPaintMs: ms,
      fps: _average(_fpsSamples, fallback: 60),
    );
  }

  double _average(Iterable<double> values, {double fallback = 0}) {
    if (values.isEmpty) {
      return fallback;
    }
    return values.reduce((double a, double b) => a + b) / values.length;
  }
}

final performanceMonitorProvider =
    StateNotifierProvider<PerformanceMonitor, PerformanceStats>(
  (ref) => PerformanceMonitor(),
);
