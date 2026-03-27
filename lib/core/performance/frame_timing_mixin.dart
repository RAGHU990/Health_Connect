import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'performance_monitor.dart';

mixin FrameTimingMixin<T extends StatefulWidget> on State<T> {
  void _handleTimings(List<FrameTiming> timings) {
    if (!mounted) {
      return;
    }
    final ProviderContainer container =
        ProviderScope.containerOf(context, listen: false);
    final PerformanceMonitor notifier =
        container.read(performanceMonitorProvider.notifier);
    for (final FrameTiming timing in timings) {
      notifier.recordPaintTime(timing.rasterDuration.inMicroseconds / 1000);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addTimingsCallback(_handleTimings);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeTimingsCallback(_handleTimings);
    super.dispose();
  }
}
