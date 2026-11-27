import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_booker/models/seat.dart';
import 'package:ticket_booker/state/ticket_filter.dart';
import 'package:ticket_booker/state/ticket_selection.dart';

Seat seat(int id, TicketType type, [SeatStatus s = SeatStatus.available]) =>
    Seat(id: id, type: type, price: 1, x: null, y: null, status: s);

void main() {
  final vip = seat(1, TicketType.vip);
  final bookedVip = seat(2, TicketType.vip, SeatStatus.booked);
  final standing = seat(3, TicketType.standing);
  late TicketSelection selection;
  late TicketFilter filter;

  setUp(() {
    selection = TicketSelection();
    filter = TicketFilter();
  });

  List<int> matching() => [
    for (final s in [vip, bookedVip, standing])
      if (filter.matches(s, selection)) s.id,
  ];

  test('no condition matches everything', () {
    expect(matching(), [1, 2, 3]);
  });

  test('values of a group add up, groups narrow each other', () {
    filter
      ..toggleType(TicketType.vip)
      ..toggleType(TicketType.standing);
    expect(matching(), [1, 2, 3]);

    filter.toggleStatus(FilterStatus.available);
    expect(matching(), [1, 3]);
  });

  test('a selected ticket counts as selected, not as available', () {
    selection.toggle(vip);

    filter.toggleStatus(FilterStatus.available);
    expect(matching(), [3]);

    filter
      ..toggleStatus(FilterStatus.available)
      ..toggleStatus(FilterStatus.selected);
    expect(matching(), [1]);
  });

  test('clear removes every condition and keeps the selection', () {
    selection.toggle(vip);
    filter
      ..toggleType(TicketType.standing)
      ..toggleStatus(FilterStatus.booked)
      ..clear();

    expect(filter.isActive, isFalse);
    expect(selection.count, 1);
  });
}
