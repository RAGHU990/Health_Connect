import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/health_repository.dart';
import '../../data/repositories/local_db_repository.dart';
import '../../data/sources/health_connect_source.dart';
import '../../data/sources/health_source_interface.dart';
import '../../data/sources/sim_source.dart';

class HealthSourceController extends StateNotifier<HealthSourceInterface> {
  HealthSourceController() : super(HealthConnectSource());

  SimSource? _simSource;

  void setSimMode(bool enabled) {
    final HealthSourceInterface current = state;
    if (enabled) {
      assert(kDebugMode, 'SimSource can only be enabled in debug.');
      final SimSource simSource = SimSource()..start();
      current.dispose();
      _simSource = simSource;
      state = simSource;
      return;
    }

    current.dispose();
    _simSource = null;
    state = HealthConnectSource();
  }

  void injectTestData() {
    _simSource?.injectGoldenDataset();
  }

  @override
  void dispose() {
    state.dispose();
    _simSource = null;
    super.dispose();
  }
}

final healthSourceProvider =
    StateNotifierProvider<HealthSourceController, HealthSourceInterface>(
  (ref) => HealthSourceController(),
);

final isSimModeProvider = Provider<bool>(
  (ref) => ref.watch(healthSourceProvider) is SimSource,
);

final localDbRepositoryProvider = Provider<LocalDbRepository>(
  (ref) {
    final LocalDbRepository repository = LocalDbRepository();
    ref.onDispose(() {
      repository.close();
    });
    return repository;
  },
);

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) {
    final HealthRepository repository = HealthRepository(
      source: ref.watch(healthSourceProvider),
      dbRepository: ref.watch(localDbRepositoryProvider),
    );
    ref.onDispose(() {
      repository.dispose();
    });
    return repository;
  },
);
