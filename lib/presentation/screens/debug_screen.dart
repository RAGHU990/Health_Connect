import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/health_provider.dart';

class DebugScreen extends ConsumerWidget {
  const DebugScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool simEnabled = ref.watch(isSimModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Debug Controls')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD8E5E2)),
              ),
              child: SwitchListTile(
                key: const Key('sim_toggle'),
                title: const Text('SimSource'),
                subtitle: Text(
                  simEnabled
                      ? 'Synthetic health data is active'
                      : 'Emit synthetic health data every 3 seconds',
                ),
                value: simEnabled,
                onChanged: (bool value) {
                  ref.read(healthSourceProvider.notifier).setSimMode(value);
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Testing Tools',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Use the golden dataset to generate deterministic chart output for screenshots and tests.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: simEnabled
                  ? () =>
                      ref.read(healthSourceProvider.notifier).injectTestData()
                  : null,
              child: const Text('Inject Golden Test Dataset'),
            ),
          ],
        ),
      ),
    );
  }
}
