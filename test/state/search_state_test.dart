import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/place.dart';
import 'package:openmaps/state/commands/command_registry.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/place.dart';
import 'package:openmaps/state/search.dart';

/// The explicit search lifecycle, exercised as a state machine: every consumer
/// reads one [SearchPhase], so the transitions below are the whole contract.
void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  SearchState state() => container.read(searchControllerProvider);
  SearchController controller() =>
      container.read(searchControllerProvider.notifier);

  test('a plain query is a results list, not an on-map browse', () async {
    // "ar" matches several sample places and names no category.
    await controller().submitText('ar');
    expect(state().phase, SearchPhase.results);
    expect(state().results, isNotEmpty);
    expect(state().lastQuery, 'ar');
  });

  test('"Show on map" turns the results list into a browse', () async {
    await controller().submitText('ar');
    controller().showOnMap();
    expect(state().phase, SearchPhase.browse);
    // The set itself is unchanged.
    expect(state().results, isNotEmpty);
  });

  test('opening a plain result ends the search', () async {
    final CommandRegistry registry = container.read(commandRegistryProvider);
    await registry.dispatch('search.query', <String, Object?>{'text': 'ar'});
    expect(state().phase, SearchPhase.results);
    final Place first = state().results.first;

    await registry.dispatch('place.select', <String, Object?>{'id': first.id});

    // The finished list (and the camera it was fitted to) is gone, so nothing
    // can later look like the map was panned away from active results.
    expect(state().phase, SearchPhase.idle);
    expect(state().results, isEmpty);
    expect(state().lastQuery, isNull);
    expect(state().resultsCamera, isNull);
    expect(container.read(selectedPlaceProvider)?.id, first.id);
  });

  test('opening a browse result keeps the browse', () async {
    final CommandRegistry registry = container.read(commandRegistryProvider);
    await registry.dispatch('search.category', <String, Object?>{
      'name': 'Cafes',
    });
    expect(state().phase, SearchPhase.browse);
    final Place first = state().results.first;

    await registry.dispatch('place.select', <String, Object?>{'id': first.id});

    // The set stays put for the user to keep picking from.
    expect(state().phase, SearchPhase.browse);
    expect(state().results, isNotEmpty);
  });

  test('an empty query and reset both return to idle', () async {
    await controller().submitText('ar');
    expect(state().phase, SearchPhase.results);

    controller().queryChanged('   ');
    expect(state().phase, SearchPhase.idle);
    expect(state().results, isEmpty);

    await controller().submitText('ar');
    controller().reset();
    expect(state().phase, SearchPhase.idle);
    expect(state().results, isEmpty);
  });
}
