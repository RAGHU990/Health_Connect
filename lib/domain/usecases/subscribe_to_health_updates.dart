import '../../data/repositories/health_repository.dart';
import '../entities/health_event.dart';

class SubscribeToHealthUpdates {
  const SubscribeToHealthUpdates(this._repository);

  final HealthRepository _repository;

  Stream<HealthEvent> call() => _repository.events;
}
