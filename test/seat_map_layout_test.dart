import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ticket_booker/data/ticket_database.dart';
import 'package:ticket_booker/models/seat.dart';
import 'package:ticket_booker/state/map_view.dart';
import 'package:ticket_booker/ui/seat_map_layout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late TicketDatabase db;

  setUp(() async {
    db = await TicketDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  test('places seats and zones inside the map without overlaps', () async {
    final map = (Offset.zero & SeatMapLayout.size).inflate(0.1);

    for (final city in [79, 1, 48]) {
      final layout = SeatMapLayout(await db.seats(city));
      final rects = [
        SeatMapLayout.stage,
        ...layout.seatRects,
        for (final zone in layout.zones) zone.area,
      ];

      expect(layout.seatRects.length, 200);
      for (var i = 0; i < rects.length; i++) {
        expect(map.expandToInclude(rects[i]), map, reason: '${rects[i]}');
        expect(rects.skip(i + 1).any(rects[i].overlaps), isFalse);
      }
    }
  });

  test('hit test is exact after zoom and pan, up to the seat edges', () async {
    const viewport = Size(400, 300);
    final layout = SeatMapLayout(await db.seats(79));
    final view = MapView(SeatMapLayout.size)
      ..startGesture(const Offset(100, 80), viewport)
      ..updateGesture(const Offset(220, 190), 3.2, viewport);

    /// Goes through screen coordinates, like a real tap.
    int? tappedId(Offset point) => layout
        .seatAt(view.toWorld(view.toScreen(point, viewport), viewport))
        ?.id;

    for (var i = 0; i < layout.seats.length; i++) {
      final rect = layout.seatRects[i];
      final inside = rect.deflate(0.5);
      for (final point in [
        rect.center,
        inside.topLeft,
        inside.topRight,
        inside.bottomLeft,
        inside.bottomRight,
      ]) {
        expect(tappedId(point), layout.seats[i].id, reason: '$point');
      }
      // Just outside the edge belongs to no seat.
      expect(tappedId(rect.centerRight.translate(0.5, 0)), isNull);
      expect(tappedId(rect.bottomCenter.translate(0, 0.5)), isNull);
    }
    expect(layout.zoneAt(layout.zones[1].area.center)?.name, 'B');
    expect(layout.zoneAt(SeatMapLayout.stage.center), isNull);
  });

  test('splits standing tickets into zones A and B', () async {
    final tickets = await db.seats(79);
    final available = tickets.where(
      (t) => t.type == TicketType.standing && t.status == SeatStatus.available,
    );

    final zones = SeatMapLayout(tickets).zones;

    expect(zones.map((z) => z.name), ['A', 'B']);
    expect(zones.map((z) => z.tickets.length), [50, 50]);
    expect(zones[0].available + zones[1].available, available.length);
  });
}
