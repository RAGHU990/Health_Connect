import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/performance/performance_monitor.dart';
import '../providers/dashboard_provider.dart';
import '../providers/health_provider.dart';
import '../widgets/layout/clinical_scaffold.dart';

class DebugScreen extends ConsumerWidget {
  const DebugScreen({super.key});

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool simEnabled = ref.watch(isSimModeProvider);
    final PerformanceStats stats = ref.watch(performanceMonitorProvider);
    final dashboardState = ref.watch(dashboardProvider);

    return ClinicalScaffold(
      currentTab: ClinicalTab.debug,
      onUtilityTap: () {
        ref.read(dashboardProvider.notifier).refresh();
        _showSnack(context, 'Benchmark data refreshed.');
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        children: <Widget>[
          Text(
            'Debug & Simulation',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Developer environment for real-time synthetic data generation and system integrity verification.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0D001933),
                  blurRadius: 22,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8EEBF1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.wifi_tethering_rounded,
                        color: Color(0xFF003354),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4FA),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'SIMSOURCE STATUS',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: const Color(0xFF003354),
                                ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: simEnabled
                                  ? const Color(0xFF00A892)
                                  : const Color(0xFF97A2BA),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Simulation Control',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Emits synthetic step and heart-rate updates through the live stream interface. This bypasses hardware sensors to test downstream pipelines.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4FA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    children: <Widget>[
                      Text(
                        'Enable SimSource',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const Spacer(),
                      Switch(
                        key: const Key('sim_toggle'),
                        value: simEnabled,
                        onChanged: (bool value) {
                          ref
                              .read(healthSourceProvider.notifier)
                              .setSimMode(value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFB10018), Color(0xFF7D0013)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x18001933),
                  blurRadius: 22,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.fingerprint_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'SALT Metadata',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Secure Anchor Layer Transparency verifies packet origin integrity and prevents synthetic spoofing from untrusted external kernels.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.76),
                      ),
                ),
                const SizedBox(height: 16),
                _MetaRow(
                  label: 'NODE_ID',
                  value:
                      '0x${AppConstants.firstCommitHash.substring(0, 3)}_${AppConstants.firstCommitHash.substring(3, 7).toUpperCase()}',
                ),
                _MetaRow(
                  label: 'SALT_HASH',
                  value: 'sha256:${AppConstants.kSalt.substring(0, 8)}...',
                ),
                const _MetaRow(
                  label: 'AUTH_STATE',
                  value: 'VERIFIED',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF0A4F88), Color(0xFF003354)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x16001933),
                  blurRadius: 24,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'SYSTEM HUD',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.68),
                        letterSpacing: 1.2,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Performance Benchmarking',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () async {
                          await ref.read(localDbRepositoryProvider).compact();
                          if (!context.mounted) {
                            return;
                          }
                          _showSnack(context, 'Database compaction complete.');
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Compact DB'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          ref
                              .read(healthSourceProvider.notifier)
                              .injectTestData();
                          _showSnack(
                            context,
                            simEnabled
                                ? 'Golden test dataset injected.'
                                : 'Enable SimSource before injecting test data.',
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF00A892),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Inject Dataset'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.14,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: <Widget>[
                    _DebugMetricTile(
                      label: 'LATENCY',
                      value: stats.avgBuildMs.toStringAsFixed(1),
                      unit: 'ms',
                    ),
                    _DebugMetricTile(
                      label: 'FPS',
                      value: stats.fps.toStringAsFixed(1),
                      unit: 'fps',
                    ),
                    _DebugMetricTile(
                      label: 'PAINT',
                      value: stats.lastPaintMs.toStringAsFixed(1),
                      unit: 'ms',
                    ),
                    _DebugMetricTile(
                      label: 'UPDATES',
                      value: '${dashboardState.updateCount}',
                      unit: 'ticks',
                      valueKey: const Key('debug_updates'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.68),
                ),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _DebugMetricTile extends StatelessWidget {
  const _DebugMetricTile({
    required this.label,
    required this.value,
    required this.unit,
    this.valueKey,
  });

  final String label;
  final String value;
  final String unit;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.66),
                ),
          ),
          const Spacer(),
          Text.rich(
            key: valueKey,
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                      ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.76),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.45,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF90FFF3),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
