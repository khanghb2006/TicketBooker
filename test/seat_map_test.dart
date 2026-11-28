import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticket_booker/models/seat.dart';
import 'package:ticket_booker/state/map_view.dart';
import 'package:ticket_booker/state/ticket_filter.dart';
import 'package:ticket_booker/state/ticket_selection.dart';
import 'package:ticket_booker/ui/seat_map.dart';
import 'package:ticket_booker/ui/seat_map_layout.dart';

const free = Seat(
  id: 1,
  type: TicketType.vip,
  price: 1,
  x: 240,
  y: 140,
  status: SeatStatus.available,
);
const booked = Seat(
  id: 2,
  type: TicketType.vip,
  price: 1,
  x: 280,
  y: 140,
  status: SeatStatus.booked,
);
const standing = Seat(
  id: 3,
  type: TicketType.standing,
  price: 1,
  x: null,
  y: null,
  status: SeatStatus.available,
);

void main() {
  final layout = SeatMapLayout([free, booked, standing]);
  late MapView view;
  late TicketSelection selection;
  late TicketFilter filter;

  setUp(() {
    view = MapView(SeatMapLayout.size);
    selection = TicketSelection();
    filter = TicketFilter();
  });

  Future<void> pumpMap(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SeatMap(
          layout: layout,
          view: view,
          selection: selection,
          filter: filter,
        ),
      ),
    ),
  );

  /// Taps where [point] of the map currently appears on screen.
  Future<void> tapMap(WidgetTester tester, Offset point) async {
    final box = tester.getRect(find.byType(SeatMap));
    await tester.tapAt(box.topLeft + view.toScreen(point, box.size));
    await tester.pumpAndSettle();
  }

  testWidgets('tapping a seat selects and deselects it', (tester) async {
    await pumpMap(tester);

    await tapMap(tester, layout.seatRects[0].center);
    expect(selection.contains(free), isTrue);

    await tapMap(tester, layout.seatRects[0].center);
    expect(selection.count, 0);
  });

  testWidgets('tapping still works after zooming and panning', (tester) async {
    await pumpMap(tester);
    await tester.drag(find.byType(SeatMap), const Offset(60, 150));
    final size = tester.getSize(find.byType(SeatMap));
    view
      ..startGesture(size.center(Offset.zero), size)
      ..updateGesture(size.center(Offset.zero), 2, size);
    await tester.pump();

    await tapMap(tester, layout.seatRects[0].center);

    expect(selection.contains(free), isTrue);
  });

  testWidgets('tapping a booked seat explains why', (tester) async {
    await pumpMap(tester);

    await tapMap(tester, layout.seatRects[1].center);

    expect(find.text('Ghế đã được đặt'), findsOneWidget);
    expect(selection.count, 0);
  });

  testWidgets('draws selection, focus and filter together', (tester) async {
    selection
      ..toggle(free)
      ..toggle(standing)
      ..focus(standing);
    filter.toggleType(TicketType.vip);
    await pumpMap(tester);

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(SeatMap),
        matching: find.byType(CustomPaint),
      ),
      paints..rrect(),
    );
    expect(layout.shapeOf(standing), same(layout.zoneShapes[1]));
    expect(layout.shapeOf(booked), same(layout.seatShapes[1]));
  });

  testWidgets('a standing zone opens a ticket counter', (tester) async {
    await pumpMap(tester);
    // The only standing ticket falls into zone B.
    await tapMap(tester, layout.zones[1].area.center);

    await tester.tap(find.byTooltip('Thêm vé'));
    await tester.pump();
    expect(selection.count, 1);

    await tester.tap(find.byTooltip('Bớt vé'));
    await tester.pump();
    expect(selection.count, 0);
  });
}
