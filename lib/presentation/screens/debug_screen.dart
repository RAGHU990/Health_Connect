import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/health_provider.dart';

class DebugScreen extends ConsumerStatefulWidget {
  const DebugScreen({super.key});

  @override
  ConsumerState<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends ConsumerState<DebugScreen> {
  bool _simEnabled = false;

  @override
  Widget build(BuildContext context) {
    assert(kDebugMode, 'DebugScreen must not be shown in release mode.');
    return Scaffold(
      appBar: AppBar(title: const Text('Debug Controls')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            SwitchListTile(
              key: const Key('sim_toggle'),
              title: const Text('SimSource'),
              subtitle:
                  const Text('Emit synthetic health data every 3 seconds'),
              value: _simEnabled,
              onChanged: (bool value) {
                setState(() => _simEnabled = value);
                ref.read(healthSourceProvider.notifier).setSimMode(value);
              },
            ),
            const Divider(),
            FilledButton.tonal(
              onPressed: () =>
                  ref.read(healthSourceProvider.notifier).injectTestData(),
              child: const Text('Inject Golden Test Dataset'),
            ),
          ],
        ),
      ),
    );
  }
}
