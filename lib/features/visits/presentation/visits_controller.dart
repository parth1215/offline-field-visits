import 'package:flutter/foundation.dart';
import '../data/fake_sync_service.dart';
import '../data/visit_store.dart';
import '../data/visit_repository_impl.dart';
import '../domain/visit.dart';
import '../domain/visit_repository.dart';

class VisitsController extends ChangeNotifier {
  VisitsController({VisitStore? store, FakeSyncService? syncService})
    : repository = VisitRepositoryImpl(store ?? VisitStore(), syncService ?? FakeSyncService());

  final VisitRepository repository;
  List<Visit> _visits = [];
  bool _online = true;
  bool _loading = true;
  bool _syncing = false;
  String? _syncError;

  List<Visit> get visits => List.unmodifiable(_visits);
  List<Visit> get todaysVisits {
    final now = DateTime.now();
    return _visits.where((v) => v.createdAt.year == now.year &&
        v.createdAt.month == now.month && v.createdAt.day == now.day).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  bool get online => _online;
  bool get loading => _loading;
  bool get syncing => _syncing;
  String? get syncError => _syncError;
  int get pendingCount => _visits.where((v) => !v.synced).length;

  Future<void> initialize() async {
    _visits = await repository.load();
    _loading = false;
    notifyListeners();
    if (_online) await syncPending();
  }

  Future<void> setOnline(bool value) async {
    _online = value;
    _syncError = null;
    notifyListeners();
    if (value) await syncPending();
  }

  Future<void> addVisit(Visit visit) async {
    _visits = [visit, ..._visits];
    await repository.save(_visits);
    notifyListeners();
    if (_online) await _syncOne(visit);
  }

  Future<void> syncPending() async {
    if (!_online || _syncing) return;
    _syncing = true;
    _syncError = null;
    notifyListeners();
    try {
      for (final visit in List<Visit>.of(_visits).where((v) => !v.synced)) {
        await repository.sync(visit);
        _replace(visit.copyWith(synced: true));
        await repository.save(_visits);
        notifyListeners();
      }
    } on FakeSyncException catch (error) {
      _syncError = error.message;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncOne(Visit visit) async {
    try {
      await repository.sync(visit);
      _replace(visit.copyWith(synced: true));
      await repository.save(_visits);
    } on FakeSyncException catch (error) {
      _syncError = error.message;
    }
    notifyListeners();
  }

  void _replace(Visit visit) {
    _visits = _visits.map((v) => v.id == visit.id ? visit : v).toList();
  }
}
