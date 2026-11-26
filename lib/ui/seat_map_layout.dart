import 'dart:ui';

import '../models/seat.dart';

/// A standing area, drawn as one block instead of single seats.
typedef StandingZone = ({String name, Rect area, int available, int total});

/// Where everything sits on the map, in map units (not screen pixels).
class SeatMapLayout {
  factory SeatMapLayout(List<Seat> tickets) {
    final seats = <Seat>[];
    final standing = <Seat>[];
    for (final ticket in tickets) {
      (ticket.type == TicketType.standing ? standing : seats).add(ticket);
    }
    // ponytail: the side is not stored, the first half by id is A. Add a Zone
    // column to SEAT if the two sides ever need different sizes or prices.
    final half = standing.length ~/ 2;
    return SeatMapLayout._(
      seats,
      [for (final seat in seats) _seatRect(seat)],
      [
        _zone('A', _leftZone, standing.take(half)),
        _zone('B', _rightZone, standing.skip(half)),
      ],
    );
  }

  SeatMapLayout._(this.seats, this.seatRects, this.zones);

  static const size = Size(912, 792);
  static const stage = Rect.fromLTWH(240, 0, 432, 100);

  /// Text and center point of each fixed label.
  static const labels = [
    ('SÂN KHẤU', Offset(456, 50)),
    ('VIP', Offset(456, 120)),
    ('STANDING', Offset(456, 370)),
    ('SITTING', Offset(96, 420)),
    ('SITTING', Offset(816, 420)),
  ];

  /// Center of the first ticket counter line, and the space between lines.
  static const firstCounter = Offset(456, 720);
  static const counterSpacing = 45.0;

  // Each zone is as wide as one half of the VIP block.
  static const _leftZone = Rect.fromLTWH(240, 400, 192, 280);
  static const _rightZone = Rect.fromLTWH(480, 400, 192, 280);

  /// Seats that have their own position (VIP and sitting).
  final List<Seat> seats;

  /// `seatRects[i]` is the area of `seats[i]`.
  final List<Rect> seatRects;

  final List<StandingZone> zones;

  static Rect _seatRect(Seat seat) =>
      Offset(seat.x!, seat.y!) & const Size.square(Seat.size);

  static StandingZone _zone(String name, Rect area, Iterable<Seat> tickets) => (
    name: name,
    area: area,
    available: tickets.where((t) => t.status == SeatStatus.available).length,
    total: tickets.length,
  );
}
