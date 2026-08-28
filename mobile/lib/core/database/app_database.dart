import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class CachedRoutes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text()();
  TextColumn get polyline => text()();
  TextColumn get maneuversJson => text()();
  TextColumn get boundingBoxJson => text()();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();
}

class LocationQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get heading => real().withDefault(const Constant(0))();
  IntColumn get ts => integer()();
  DateTimeColumn get queuedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [CachedRoutes, LocationQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;

  Future<void> cacheRoute({
    required String sessionId,
    required String polyline,
    required String maneuversJson,
    required String boundingBoxJson,
  }) async {
    await into(cachedRoutes).insertOnConflictUpdate(
      CachedRoutesCompanion.insert(
        sessionId: sessionId,
        polyline: polyline,
        maneuversJson: maneuversJson,
        boundingBoxJson: boundingBoxJson,
      ),
    );
  }

  Future<CachedRoute?> getRoute(String sessionId) {
    return (select(cachedRoutes)..where((t) => t.sessionId.equals(sessionId)))
        .getSingleOrNull();
  }

  Future<void> enqueueLocation({
    required String sessionId,
    required double lat,
    required double lng,
    required double heading,
    required int ts,
  }) async {
    await into(locationQueue).insert(
      LocationQueueCompanion.insert(
        sessionId: sessionId,
        lat: lat,
        lng: lng,
        heading: Value(heading),
        ts: ts,
      ),
    );
    final count = await (select(locationQueue)
          ..where((t) => t.sessionId.equals(sessionId)))
        .get()
        .then((rows) => rows.length);
    if (count > 50) {
      final oldest = await (select(locationQueue)
            ..where((t) => t.sessionId.equals(sessionId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)])
            ..limit(count - 50))
          .get();
      for (final row in oldest) {
        await (delete(locationQueue)..where((t) => t.id.equals(row.id))).go();
      }
    }
  }

  Future<List<LocationQueueData>> drainQueue(String sessionId) async {
    final rows = await (select(locationQueue)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    await (delete(locationQueue)..where((t) => t.sessionId.equals(sessionId))).go();
    return rows;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'baikers.sqlite'));
    return NativeDatabase(file);
  });
}
