import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/osm/area_outline_assembler.dart';
import 'package:openmaps/domain/entities/area_outline.dart';
import 'package:openmaps/domain/entities/lat_lon.dart';
import 'package:openmaps/domain/entities/lat_lon_bounds.dart';

void main() {
  const LatLon a = LatLon(0, 0);
  const LatLon b = LatLon(0, 10);
  const LatLon c = LatLon(10, 10);
  const LatLon d = LatLon(10, 0);
  const LatLon inner1 = LatLon(2, 2);
  const LatLon inner2 = LatLon(2, 4);
  const LatLon inner3 = LatLon(4, 4);
  const LatLon inner4 = LatLon(4, 2);

  group('AreaOutlineAssembler', () {
    test('stitches member ways into one closed ring', () {
      final AreaOutline outline = AreaOutlineAssembler.assemble(
        outer: <List<LatLon>>[
          <LatLon>[a, b, c],
          <LatLon>[c, d, a],
        ],
      );
      expect(outline.areas, hasLength(1));
      final AreaPolygon area = outline.areas.first;
      expect(area.isDrawable, isTrue);
      expect(area.outer.first, area.outer.last);
      expect(area.holes, isEmpty);
    });

    test('orders the fragments regardless of input order', () {
      final AreaOutline outline = AreaOutlineAssembler.assemble(
        outer: <List<LatLon>>[
          <LatLon>[c, d, a],
          <LatLon>[a, b, c],
        ],
      );
      expect(outline.areas, hasLength(1));
      expect(outline.areas.first.outer.first, outline.areas.first.outer.last);
    });

    test('nests an inner ring that falls inside the outer one', () {
      final AreaOutline outline = AreaOutlineAssembler.assemble(
        outer: <List<LatLon>>[
          <LatLon>[a, b, c],
          <LatLon>[c, d, a],
        ],
        inner: <List<LatLon>>[
          <LatLon>[inner1, inner2, inner3, inner4, inner1],
        ],
      );
      expect(outline.areas, hasLength(1));
      expect(outline.areas.first.holes, hasLength(1));
    });

    test('keeps an unclosed fragment as a line', () {
      final AreaOutline outline = AreaOutlineAssembler.assemble(
        extraLines: <List<LatLon>>[
          <LatLon>[a, b, c],
        ],
      );
      expect(outline.areas, isEmpty);
      expect(outline.lines, hasLength(1));
      expect(outline.lines.first, <LatLon>[a, b, c]);
    });

    test('turns an open outer fragment into a line, not a broken ring', () {
      final AreaOutline outline = AreaOutlineAssembler.assemble(
        outer: <List<LatLon>>[
          <LatLon>[a, b, c],
        ],
      );
      expect(outline.areas, isEmpty);
      expect(outline.lines, hasLength(1));
    });

    test('drops degenerate fragments and never throws', () {
      expect(AreaOutlineAssembler.assemble().isEmpty, isTrue);
      expect(
        AreaOutlineAssembler.assemble(
          outer: <List<LatLon>>[
            <LatLon>[],
            <LatLon>[a],
          ],
        ).isEmpty,
        isTrue,
      );
    });

    test('reports the rectangle covering every vertex', () {
      final AreaOutline outline = AreaOutlineAssembler.assemble(
        outer: <List<LatLon>>[
          <LatLon>[a, b, c],
          <LatLon>[c, d, a],
        ],
      );
      expect(outline.bounds?.south, 0);
      expect(outline.bounds?.north, 10);
      expect(outline.bounds?.west, 0);
      expect(outline.bounds?.east, 10);
    });

    test('rectangle factory covers the given bounds', () {
      final AreaOutline outline = AreaOutline.rectangle(
        const LatLonBounds(north: 52.7, south: 52.3, east: 13.8, west: 13.0),
      );
      expect(outline.areas, hasLength(1));
      expect(outline.areas.first.outer, hasLength(5));
      expect(outline.bounds?.north, 52.7);
      expect(outline.bounds?.west, 13.0);
    });

    test('connectedComponent keeps only the run touching the seed', () {
      final List<LatLon> seed = <LatLon>[a, b];
      final List<LatLon> connected = <LatLon>[b, c];
      final List<LatLon> elsewhere = <LatLon>[
        const LatLon(40, 40),
        const LatLon(40, 41),
      ];
      final List<List<LatLon>> component =
          AreaOutlineAssembler.connectedComponent(seed, <List<LatLon>>[
            seed,
            connected,
            elsewhere,
          ]);
      expect(component, hasLength(2));
      expect(
        component
            .expand((List<LatLon> w) => w)
            .any((LatLon p) => p.latitude == 40),
        isFalse,
        reason: 'a disconnected same-name way is dropped',
      );
    });

    test('lines() chains a run into one polyline, never a filled ring', () {
      final List<List<LatLon>> lines = AreaOutlineAssembler.lines(
        <List<LatLon>>[
          <LatLon>[a, b, c],
          <LatLon>[c, d, a],
        ],
      );
      expect(lines, hasLength(1));
      expect(lines.first.first, lines.first.last);
    });
  });
}
