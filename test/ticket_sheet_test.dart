import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticket_booker/models/seat.dart';
import 'package:ticket_booker/state/map_view.dart';
import 'package:ticket_booker/state/ticket_selection.dart';
import 'package:ticket_booker/ui/seat_map_layout.dart';
import 'package:ticket_booker/ui/ticket_sheet.dart';

Seat ticket(int id, TicketType type, {double? x, double? y}) => Seat(
  id: id,
  type: type,
  price: 1500000,
  x: x,
  y: y,
  status: SeatStatus.available,
);

void main() {
  final vip = ticket(1, TicketType.vip, x: 240, y: 140);
  final standing = ticket(2, TicketType.standing);
  final layout = SeatMapLayout([vip, standing]);
  late MapView view;
  late TicketSelection selection;

  setUp(() {
    view = MapView(SeatMapLayout.size);
    selection = TicketSelection();
  });

  Future<void> pumpSheet(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TicketSheet(
          layout: layout,
          view: view,
          selection: selection,
          maxSize: 0.6,
        ),
      ),
    ),
  );

  Future<void> expand(WidgetTester tester) async {
    await tester.tap(find.textContaining('Đã chọn'));
    await tester.pumpAndSettle();
  }

  testWidgets('the summary follows the selection', (tester) async {
    await pumpSheet(tester);
    expect(find.text('Đã chọn 0/5 vé'), findsOneWidget);

    selection
      ..toggle(vip)
      ..toggle(standing);
    await tester.pump();

    expect(find.text('Đã chọn 2/5 vé'), findsOneWidget);
    expect(find.text('3.000.000 đ'), findsOneWidget);
  });

  testWidgets('expanding lists the tickets without covering everything', (
    tester,
  ) async {
    selection
      ..toggle(vip)
      ..toggle(standing);
    await pumpSheet(tester);

    await expand(tester);

    expect(find.text('Ghế VIP #1'), findsOneWidget);
    expect(find.text('Vé đứng khu B #2'), findsOneWidget);
    final screen = tester.getSize(find.byType(Scaffold));
    final top = tester.getTopLeft(find.byType(CustomScrollView)).dy;
    expect(top, closeTo(screen.height * 0.4, 1));
  });

  testWidgets('deleting a ticket deselects it', (tester) async {
    selection.toggle(vip);
    await pumpSheet(tester);
    await expand(tester);

    await tester.tap(find.byTooltip('Xóa vé'));
    await tester.pump();

    expect(selection.contains(vip), isFalse);
    expect(find.text('Ghế VIP #1'), findsNothing);
  });

  testWidgets('tapping a ticket shows it on the map', (tester) async {
    selection.toggle(vip);
    await pumpSheet(tester);
    await expand(tester);

    await tester.tap(find.text('Ghế VIP #1'));
    await tester.pumpAndSettle();

    const viewport = Size(400, 300);
    expect(selection.focused, vip);
    expect(view.zoom, greaterThan(MapView.minZoom));
    expect(
      view.toScreen(layout.areaOf(vip).center, viewport),
      viewport.center(Offset.zero),
    );
    // The sheet collapsed again.
    final screen = tester.getSize(find.byType(Scaffold));
    expect(
      tester.getTopLeft(find.byType(CustomScrollView)).dy,
      closeTo(screen.height - TicketSheet.collapsedHeight, 1),
    );
  });
}
