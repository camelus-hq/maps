import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/in_memory_app_database.dart';
import 'package:openmaps/data/local/database/database_place_visits_repository.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place_visit.dart';
import 'package:openmaps/domain/entities/review_place.dart';

void main() {
  PlaceVisit visit(String id, {int at = 0}) => PlaceVisit(
    placeId: id,
    name: 'Place $id',
    position: const LatLon(52.52, 13.405),
    category: 'cafe',
    visitedAt: DateTime.utc(2026, 5, 1).add(Duration(minutes: at)),
  );

  test('recorded visits read back newest-first', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    await repo.recordVisit(visit('node/1'));
    await repo.recordVisit(visit('node/2'));
    await repo.recordVisit(visit('node/3'));
    expect(
      (await repo.pendingVisits()).map((PlaceVisit v) => v.placeId),
      <String>['node/3', 'node/2', 'node/1'],
    );
  });

  test('recording the same place replaces rather than duplicates', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    await repo.recordVisit(visit('node/1'));
    await repo.recordVisit(visit('node/1', at: 5));
    final List<PlaceVisit> visits = await repo.pendingVisits();
    expect(visits, hasLength(1));
    expect(visits.single.visitedAt, DateTime.utc(2026, 5, 1, 0, 5));
  });

  test('the oldest visits are dropped past the cap', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    for (int i = 0; i < DatabasePlaceVisitsRepository.hardMaxVisits + 5; i++) {
      await repo.recordVisit(visit('node/$i', at: i));
    }
    expect(
      (await repo.pendingVisits()),
      hasLength(DatabasePlaceVisitsRepository.hardMaxVisits),
    );
  });

  test('removePendingVisit drops one place', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    await repo.recordVisit(visit('node/1'));
    await repo.recordVisit(visit('node/2'));
    await repo.removePendingVisit(ReviewPlace.keyFor('node/1'));
    expect(
      (await repo.pendingVisits()).map((PlaceVisit v) => v.placeId),
      <String>['node/2'],
    );
  });

  test('markReviewed remembers the key and drops the pending visit', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    await repo.recordVisit(visit('node/1'));
    final String key = ReviewPlace.keyFor('node/1');
    await repo.markReviewed(key);
    expect(await repo.reviewedPlaceKeys(), <String>[key]);
    expect(await repo.pendingVisits(), isEmpty);
  });

  test('markReviewed ignores a key outside our namespace', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    await repo.markReviewed('not-a-place-key');
    expect(await repo.reviewedPlaceKeys(), isEmpty);
  });

  test('markReviewed is de-duplicated and newest-first', () async {
    final repo = DatabasePlaceVisitsRepository(database: InMemoryAppDatabase());
    final String a = ReviewPlace.keyFor('node/1');
    final String b = ReviewPlace.keyFor('node/2');
    await repo.markReviewed(a);
    await repo.markReviewed(b);
    await repo.markReviewed(a);
    expect(await repo.reviewedPlaceKeys(), <String>[a, b]);
  });

  test(
    'clearPendingVisits and clearReviewedPlaceKeys empty the store',
    () async {
      final repo = DatabasePlaceVisitsRepository(
        database: InMemoryAppDatabase(),
      );
      await repo.recordVisit(visit('node/1'));
      await repo.markReviewed(ReviewPlace.keyFor('node/2'));
      await repo.clearPendingVisits();
      await repo.clearReviewedPlaceKeys();
      expect(await repo.pendingVisits(), isEmpty);
      expect(await repo.reviewedPlaceKeys(), isEmpty);
    },
  );

  test('a corrupt stored value reads back empty, not fatal', () async {
    final InMemoryAppDatabase db = InMemoryAppDatabase();
    await db.writeSetting(
      DatabasePlaceVisitsRepository.pendingKey,
      '{ not json',
    );
    await db.writeSetting(DatabasePlaceVisitsRepository.reviewedKey, '"x"');
    final repo = DatabasePlaceVisitsRepository(database: db);
    expect(await repo.pendingVisits(), isEmpty);
    expect(await repo.reviewedPlaceKeys(), isEmpty);
  });
}
