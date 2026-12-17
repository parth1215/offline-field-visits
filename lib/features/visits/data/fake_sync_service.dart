import '../domain/visit.dart';

/// A deterministic local stand-in for a server. Set [failNext] to simulate
/// transient failures without requiring a backend or network connection.
class FakeSyncService {
  bool failNext = false;

  Future<void> sync(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (failNext) {
      failNext = false;
      throw const FakeSyncException('The server could not be reached.');
    }
  }
}

class FakeSyncException implements Exception {
  const FakeSyncException(this.message);
  final String message;
  @override
  String toString() => message;
}
