import 'visit.dart';

abstract interface class VisitRepository {
  Future<List<Visit>> load();
  Future<void> save(List<Visit> visits);
  Future<void> sync(Visit visit);
}
