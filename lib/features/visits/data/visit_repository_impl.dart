import '../domain/visit.dart';
import '../domain/visit_repository.dart';
import 'fake_sync_service.dart';
import 'visit_store.dart';

class VisitRepositoryImpl implements VisitRepository {
  const VisitRepositoryImpl(this.store, this.syncService);
  final VisitStore store;
  final FakeSyncService syncService;

  @override
  Future<List<Visit>> load() => store.load();

  @override
  Future<void> save(List<Visit> visits) => store.save(visits);

  @override
  Future<void> sync(Visit visit) => syncService.sync(visit);
}
