import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticket_booker/models/seat.dart';
import 'package:ticket_booker/state/map_view.dart';
import 'package:ticket_booker/state/ticket_filter.dart';
import 'package:ticket_booker/state/ticket_selection.dart';
import 'package:ticket_booker/ui/map_toolbar.dart';
import 'package:ticket_booker/ui/seat_map.dart';
import 'package:ticket_booker/ui/seat_map_layout.dart';

const vip = Seat(
  id: 1,
  type: TicketType.vip,
  price: 1,
  x: 240,
  y: 140,
  status: SeatStatus.available,
);

void main() {
  final layout = SeatMapLayout([vip]);
  late MapView view;
  late TicketSelection selection;
  late TicketFilter filter;

  setUp(() {
    view = MapView(SeatMapLayout.size);
    selection = TicketSelection();
    filter = TicketFilter();
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            MapToolbar(
              layout: layout,
              view: view,
              selection: selection,
              filter: filter,
            ),
            Expanded(
              child: SeatMap(
                layout: layout,
                view: view,
                selection: selection,
                filter: filter,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('shows the condition, an empty notice, and clears', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đang chọn'));
    await tester.pumpAndSettle();

    expect(find.text('0 vé · Đang chọn'), findsOneWidget);
    expect(find.text('Không có vé nào phù hợp'), findsOneWidget);

    // Selecting a ticket updates the result right away.
    selection.toggle(vip);
    await tester.pump();
    expect(find.text('1 vé · Đang chọn'), findsOneWidget);
    expect(find.text('Không có vé nào phù hợp'), findsNothing);

    await tester.tap(find.byTooltip('Lọc')); // closes the menu
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Xóa lọc'));
    await tester.pump();
    expect(filter.isActive, isFalse);
    expect(selection.contains(vip), isTrue);
  });

  testWidgets('Reset View glides home and keeps tickets and filter', (
    tester,
  ) async {
    selection.toggle(vip);
    filter.toggleType(TicketType.vip);
    view.focusOn(Offset.zero, 4);
    await pump(tester);

    await tester.tap(find.byTooltip('Reset View'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(view.zoom, inExclusiveRange(MapView.minZoom, 4)); // on the way

    await tester.pumpAndSettle();
    expect(view.camera, view.homeCamera);
    expect(selection.count, 1);
    expect(filter.isActive, isTrue);
  });

  testWidgets('moving the map stops the reset', (tester) async {
    view.focusOn(Offset.zero, 4);
    await pump(tester);

    await tester.tap(find.byTooltip('Reset View'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    view.focusOn(const Offset(100, 100), 3);
    await tester.pumpAndSettle();

    expect(view.camera, (center: const Offset(100, 100), zoom: 3.0));
  });
}
