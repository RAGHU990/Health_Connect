import 'dart:async';
import 'dart:collection';

import 'package:flutter/scheduler.dart';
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
  final Queue<double> _pendingBuildTimes = Queue<double>();
  final Queue<double> _pendingFpsSamples = Queue<double>();
  double? _pendingLastPaintMs;
  bool _flushScheduled = false;

  void recordFrameTiming(FrameTiming timing) {
    _pendingBuildTimes.add(timing.buildDuration.inMicroseconds / 1000);
    _pendingLastPaintMs = timing.rasterDuration.inMicroseconds / 1000;

    final int totalSpanMicros = timing.totalSpan.inMicroseconds;
    if (totalSpanMicros > 0) {
      final double fps = 1000000 / totalSpanMicros;
      if (fps.isFinite) {
        _pendingFpsSamples.add(fps.clamp(0, 120).toDouble());
      }
    }
    _scheduleFlush();
  }

  void _scheduleFlush() {
    if (_flushScheduled) {
      return;
    }
    _flushScheduled = true;
    Future<void>(() {
      _flushScheduled = false;
      _flushPending();
    });
  }

  void _flushPending() {
    if (!mounted) {
      return;
    }
    while (_pendingBuildTimes.isNotEmpty) {
      _buildTimes.add(_pendingBuildTimes.removeFirst());
      if (_buildTimes.length > 60) {
        _buildTimes.removeFirst();
      }
    }
    while (_pendingFpsSamples.isNotEmpty) {
      _fpsSamples.add(_pendingFpsSamples.removeFirst());
      if (_fpsSamples.length > 30) {
        _fpsSamples.removeFirst();
      }
    }

    state = PerformanceStats(
      avgBuildMs: _average(_buildTimes),
      lastPaintMs: _pendingLastPaintMs ?? state.lastPaintMs,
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
