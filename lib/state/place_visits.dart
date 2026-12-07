import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/place.dart';
import '../domain/entities/place_visit.dart';
import '../domain/ports/place_visits_repository.dart';
import '../domain/ports/review_service.dart';
import 'navigation.dart';
import 'place.dart';
import 'ports.dart';
import 'reviews.dart';
import 'route.dart';
import 'social.dart';

/// Offers a "Write a review" sheet for a place the user successfully navigated
/// to, **on the next launch**.
///
/// A successful navigation records a [PlaceVisit] (see `RecordPlaceVisit`);
/// this controller snapshots the pending visits once, when the app opens, and
/// offers the newest one the user has not already reviewed — then forgets it, so
/// it is offered exactly once. A navigation finished during the current session
/// is deliberately **not** offered until the next launch.
///
/// It waits for a calm moment: no active guidance, no directions preview, no
/// open place/friend sheet and no open composer. It never offers a review when
/// the user cannot publish (not signed in).
class ReviewReminderController extends Notifier<bool> {
  /// Whether this app run already offered a review.
  bool _prompted = false;

  /// Whether the launch-time snapshot has loaded.
  bool _ready = false;

  /// The pending visits captured when the app opened (newest first).
  List<PlaceVisit> _visits = const <PlaceVisit>[];

  /// The place keys the user had already reviewed when the app opened.
  Set<String> _reviewed = const <String>{};

  @override
  bool build() {
    unawaited(_snapshot());
    // Re-attempt once the environment settles. Each callback is guarded inside
    // [maybePrompt] and harmless when the offer has already happened.
    ref.listen<NavState>(navigationControllerProvider, (
      NavState? _,
      NavState next,
    ) {
      if (next.status == NavStatus.idle) {
        unawaited(maybePrompt());
      }
    });
    ref.listen<RouteState>(routeControllerProvider, (
      RouteState? _,
      RouteState next,
    ) {
      if (next.status == RouteStatus.idle) {
        unawaited(maybePrompt());
      }
    });
    ref.listen<Place?>(selectedPlaceProvider, (Place? _, Place? next) {
      if (next == null) {
        unawaited(maybePrompt());
      }
    });
    return false;
  }

  Future<void> _snapshot() async {
    final PlaceVisitsRepository repository = ref.read(
      placeVisitsRepositoryProvider,
    );
    final List<PlaceVisit> visits = await repository.pendingVisits();
    final Set<String> reviewed = (await repository.reviewedPlaceKeys()).toSet();
    if (!ref.mounted) {
      return;
    }
    _visits = visits;
    _reviewed = reviewed;
    _ready = true;
    unawaited(maybePrompt());
  }

  /// Offers the next pending visit, returning whether the composer was opened.
  ///
  /// Safe to call repeatedly; it keeps waiting until the environment allows the
  /// offer (or never offers, if it already did this session).
  Future<bool> maybePrompt() async {
    if (_prompted || !_ready) {
      return false;
    }
    if (ref.read(navigationControllerProvider).status != NavStatus.idle ||
        ref.read(routeControllerProvider).status != RouteStatus.idle ||
        ref.read(selectedPlaceProvider) != null ||
        ref.read(selectedFriendProvider) != null) {
      return false;
    }
    final ReviewService service = ref.read(reviewServiceProvider);
    // Without a signed-in identity a review cannot be published, so there is
    // nothing useful to offer; the visit stays pending for a later launch.
    if (!service.isLoggedIn) {
      return false;
    }
    if (ref.read(reviewComposerProvider).isOpen) {
      return false;
    }
    final PlaceVisit? chosen = _firstUnreviewed(_visits, _reviewed);
    if (chosen == null) {
      return false;
    }
    return _open(chosen);
  }

  /// Opens the composer for the newest pending visit the user has not reviewed
  /// **from the current store**, ignoring the launch snapshot.
  ///
  /// The drive/testing affordance behind `visits.prompt` (and the way to verify
  /// the sheet without restarting), so it works even for a visit recorded this
  /// session. It never re-checks sign-in — the composer surfaces that itself.
  Future<bool> promptNow() async {
    if (ref.read(reviewComposerProvider).isOpen) {
      return false;
    }
    final PlaceVisitsRepository repository = ref.read(
      placeVisitsRepositoryProvider,
    );
    final List<PlaceVisit> visits = await repository.pendingVisits();
    final Set<String> reviewed = (await repository.reviewedPlaceKeys()).toSet();
    if (!ref.mounted) {
      return false;
    }
    final PlaceVisit? chosen = _firstUnreviewed(visits, reviewed);
    if (chosen == null) {
      return false;
    }
    return _open(chosen);
  }

  static PlaceVisit? _firstUnreviewed(
    List<PlaceVisit> visits,
    Set<String> reviewed,
  ) {
    for (final PlaceVisit visit in visits) {
      // Newest first; skip anything the user already reviewed.
      if (!reviewed.contains(visit.placeKey)) {
        return visit;
      }
    }
    return null;
  }

  Future<bool> _open(PlaceVisit visit) async {
    _prompted = true;
    await ref
        .read(placeVisitsRepositoryProvider)
        .removePendingVisit(visit.placeKey);
    if (!ref.mounted) {
      return false;
    }
    ref.read(reviewComposerProvider.notifier).open(visit.toPlace());
    state = true;
    return true;
  }
}

final NotifierProvider<ReviewReminderController, bool> reviewReminderProvider =
    NotifierProvider<ReviewReminderController, bool>(
      ReviewReminderController.new,
    );
