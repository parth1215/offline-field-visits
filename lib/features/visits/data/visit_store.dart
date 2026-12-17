import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../domain/visit.dart';

/// SQLite-backed device storage. Writes are transactional so a visit list
/// update cannot leave a partially written database if the app is interrupted.
class VisitStore {
  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final documents = await getApplicationDocumentsDirectory();
    _db = await openDatabase(
      '${documents.path}/field_visits.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE visits (
            id TEXT PRIMARY KEY,
            shop_name TEXT NOT NULL,
            outcome TEXT NOT NULL,
            note TEXT NOT NULL,
            created_at TEXT NOT NULL,
            photo_path TEXT,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('CREATE INDEX visits_created_at ON visits(created_at)');
        await db.execute('CREATE INDEX visits_synced ON visits(synced)');
      },
    );
    return _db!;
  }

  Future<List<Visit>> load() async {
    final rows = await (await _database).query('visits', orderBy: 'created_at DESC');
    return rows.map((row) => Visit(
      id: row['id'] as String,
      shopName: row['shop_name'] as String,
      outcome: VisitOutcome.values.byName(row['outcome'] as String),
      note: row['note'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      photoPath: row['photo_path'] as String?,
      synced: (row['synced'] as int) == 1,
    )).toList();
  }

  Future<void> save(List<Visit> visits) async {
    final db = await _database;
    await db.transaction((transaction) async {
      await transaction.delete('visits');
      final batch = transaction.batch();
      for (final visit in visits) {
        batch.insert('visits', {
          'id': visit.id,
          'shop_name': visit.shopName,
          'outcome': visit.outcome.name,
          'note': visit.note,
          'created_at': visit.createdAt.toIso8601String(),
          'photo_path': visit.photoPath,
          'synced': visit.synced ? 1 : 0,
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
