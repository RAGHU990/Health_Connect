import '../../core/utils/decimation_utils.dart';
import '../../data/repositories/health_repository.dart';

class GetHrChartData {
  const GetHrChartData(this._repository);

  final HealthRepository _repository;

  Future<List<ChartPoint>> call({required int minutes}) {
    return _repository.getHeartRateChartData(minutes: minutes);
  }
}
