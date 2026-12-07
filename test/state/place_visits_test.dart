import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_place_visits_repository.dart';
import 'package:openmaps/data/fakes/fake_review_service.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/place_visit.dart';
import 'package:openmaps/domain/entities/review_place.dart';
import 'package:openmaps/state/place_visits.dart';
import 'package:openmaps/state/ports.dart';
import 'package:openmaps/state/reviews.dart';

void main() {
  PlaceVisit visit(String id) => PlaceVisit(
    placeId: id,
    name: 'Place $id',
    position: const LatLon(52.52, 13.405),
    category: 'cafe',
    visitedAt: DateTime.utc(2026, 5, 1),
  );

  ProviderContainer containerWith(
    FakePlaceVisitsRepository repository, {
    bool signedIn = true,
  }) => ProviderContainer(
    overrides: <Override>[
      placeVisitsRepositoryProvider.overrideWithValue(repository),
      if (!signedIn)
        reviewServiceProvider.overrideWithValue(
          FakeReviewService(signedIn: false),
        ),
    ],
  );

  test('opens the composer for the pending visit and consumes it', () async {
    final FakePlaceVisitsRepository repository = FakePlaceVisitsRepository();
    await repository.recordVisit(visit('node/1'));
    final ProviderContainer container = containerWith(repository);
    addTearDown(container.dispose);

    container.read(reviewReminderProvider);
    await pumpEventQueue();

    expect(container.read(reviewComposerProvider).isOpen, isTrue);
    expect(container.read(reviewComposerProvider).place?.id, 'node/1');
    expect(await repository.pendingVisits(), isEmpty);
  });

  test('skips a place the user has already reviewed', () async {
    final FakePlaceVisitsRepository repository = FakePlaceVisitsRepository();
    await repository.markReviewed(ReviewPlace.keyFor('node/1'));
    await repository.recordVisit(visit('node/1'));
    final ProviderContainer container = containerWith(repository);
    addTearDown(container.dispose);

    container.read(reviewReminderProvider);
    await pumpEventQueue();

    expect(container.read(reviewComposerProvider).isOpen, isFalse);
    expect(await repository.pendingVisits(), hasLength(1));
  });

  test('does not prompt when the user is signed out', () async {
    final FakePlaceVisitsRepository repository = FakePlaceVisitsRepository();
    await repository.recordVisit(visit('node/1'));
    final ProviderContainer container = containerWith(
      repository,
      signedIn: false,
    );
    addTearDown(container.dispose);

    container.read(reviewReminderProvider);
    await pumpEventQueue();

    expect(container.read(reviewComposerProvider).isOpen, isFalse);
    // Kept for a later launch, once the user can publish.
    expect(await repository.pendingVisits(), hasLength(1));
  });

  test(
    'a visit recorded after launch is not offered until the next run',
    () async {
      final FakePlaceVisitsRepository repository = FakePlaceVisitsRepository();
      final ProviderContainer container = containerWith(repository);
      addTearDown(container.dispose);

      container.read(reviewReminderProvider);
      await pumpEventQueue();

      await repository.recordVisit(visit('node/1'));
      expect(
        await container.read(reviewReminderProvider.notifier).maybePrompt(),
        isFalse,
      );
      expect(container.read(reviewComposerProvider).isOpen, isFalse);
    },
  );

  test('promptNow offers a visit recorded this session', () async {
    final FakePlaceVisitsRepository repository = FakePlaceVisitsRepository();
    final ProviderContainer container = containerWith(repository);
    addTearDown(container.dispose);

    container.read(reviewReminderProvider);
    await pumpEventQueue();

    await repository.recordVisit(visit('node/1'));
    expect(
      await container.read(reviewReminderProvider.notifier).promptNow(),
      isTrue,
    );
    expect(container.read(reviewComposerProvider).isOpen, isTrue);
    expect(await repository.pendingVisits(), isEmpty);
  });

  test('offers at most once per app run', () async {
    final FakePlaceVisitsRepository repository = FakePlaceVisitsRepository();
    await repository.recordVisit(visit('node/1'));
    final ProviderContainer container = containerWith(repository);
    addTearDown(container.dispose);

    container.read(reviewReminderProvider);
    await pumpEventQueue();
    expect(container.read(reviewComposerProvider).isOpen, isTrue);

    container.read(reviewComposerProvider.notifier).close();
    await repository.recordVisit(visit('node/2'));
    expect(
      await container.read(reviewReminderProvider.notifier).maybePrompt(),
      isFalse,
    );
    expect(container.read(reviewComposerProvider).isOpen, isFalse);
  });
}
