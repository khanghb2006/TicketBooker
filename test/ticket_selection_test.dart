import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_booker/models/seat.dart';
import 'package:ticket_booker/state/ticket_selection.dart';

Seat seat(int id, [SeatStatus status = SeatStatus.available]) => Seat(
  id: id,
  type: TicketType.standing,
  price: 1,
  x: null,
  y: null,
  status: status,
);

void main() {
  late TicketSelection selection;
  setUp(() => selection = TicketSelection());

  test('toggle selects, then deselects, without touching other seats', () {
    selection.toggle(seat(1));

    expect(selection.toggle(seat(2)), ToggleResult.selected);
    expect(selection.toggle(seat(2)), ToggleResult.deselected);
    expect(selection.contains(seat(1)), isTrue);
    expect(selection.count, 1);
  });

  test('refuses booked and locked seats', () {
    for (final status in [SeatStatus.booked, SeatStatus.locked]) {
      expect(selection.toggle(seat(1, status)), ToggleResult.unavailable);
    }
    expect(selection.count, 0);
  });

  test('stops at the ticket limit', () {
    for (var id = 1; id <= TicketSelection.maxTickets; id++) {
      selection.toggle(seat(id));
    }

    expect(selection.toggle(seat(99)), ToggleResult.limitReached);
    expect(selection.canAddFrom([seat(99)]), isFalse);
    expect(selection.count, TicketSelection.maxTickets);
  });

  test('adds and removes free tickets of a zone', () {
    final zone = [seat(1, SeatStatus.booked), seat(2), seat(3)];

    selection
      ..addFrom(zone)
      ..addFrom(zone)
      ..addFrom(zone); // nothing free is left
    expect(selection.countIn(zone), 2);
    expect(selection.canAddFrom(zone), isFalse);

    selection.removeFrom(zone);
    expect(selection.countIn(zone), 1);
  });

  test('focus only follows a selected ticket', () {
    selection.focus(seat(1));
    expect(selection.focused, isNull);

    selection
      ..toggle(seat(1))
      ..focus(seat(1))
      ..remove(seat(1));
    expect(selection.focused, isNull);
    expect(selection.total, 0);
  });

  test('clear notifies listeners only when something changes', () {
    var changes = 0;
    selection.addListener(() => changes++);

    selection.clear();
    selection.toggle(seat(1));
    selection.clear();

    expect(changes, 2);
    expect(selection.count, 0);
  });
}
