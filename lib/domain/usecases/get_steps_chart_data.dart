import '../../core/utils/decimation_utils.dart';
import '../../data/repositories/health_repository.dart';

class GetStepsChartData {
  const GetStepsChartData(this._repository);

  final HealthRepository _repository;

  Future<List<ChartPoint>> call({required int minutes}) {
    return _repository.getStepChartData(minutes: minutes);
  }
}
