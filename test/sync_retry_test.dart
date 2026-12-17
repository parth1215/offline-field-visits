import 'package:flutter_test/flutter_test.dart';
import 'package:offline_feature_test/features/visits/data/fake_sync_service.dart';
import 'package:offline_feature_test/features/visits/data/visit_store.dart';
import 'package:offline_feature_test/features/visits/domain/visit.dart';
import 'package:offline_feature_test/features/visits/presentation/visits_controller.dart';

class MemoryVisitStore extends VisitStore {
  List<Visit> data = [];
  @override
  Future<List<Visit>> load() async => List.of(data);
  @override
  Future<void> save(List<Visit> visits) async => data = List.of(visits);
}

void main() {
  test('keeps a visit pending offline, then retries and marks it synced', () async {
    final store = MemoryVisitStore();
    final sync = FakeSyncService();
    final controller = VisitsController(store: store, syncService: sync);
    await controller.setOnline(false);
    final visit = Visit(id: '1', shopName: 'Green Basket', outcome: VisitOutcome.sale,
      note: '', createdAt: DateTime.now());

    await controller.addVisit(visit);
    expect(controller.pendingCount, 1);
    expect(store.data.single.synced, isFalse);

    sync.failNext = true;
    await controller.setOnline(true);
    expect(controller.pendingCount, 1);
    expect(controller.syncError, isNotNull);

    await controller.syncPending();
    expect(controller.pendingCount, 0);
    expect(store.data.single.synced, isTrue);
    controller.dispose();
  });

  test('loads locally saved visits after controller restart', () async {
    final store = MemoryVisitStore();
    final visit = Visit(id: '2', shopName: 'Corner Shop', outcome: VisitOutcome.followUp,
      note: 'Call Friday', createdAt: DateTime.now());
    await store.save([visit]);
    final controller = VisitsController(store: store)..initialize();
    await Future<void>.delayed(const Duration(milliseconds: 1));
    expect(controller.visits.single.shopName, 'Corner Shop');
    controller.dispose();
  });
}
