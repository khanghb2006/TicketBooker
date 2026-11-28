import 'dart:ui';

import '../models/seat.dart';

/// A standing area, drawn as one block instead of single seats.
typedef StandingZone = ({
  String name,
  Rect area,
  List<Seat> tickets,
  int available,
});

/// Rounded boxes of one map area, built once so painting creates none.
class MapShape {
  MapShape(Rect area)
    : box = rounded(area),
      veil = rounded(area.inflate(2)), // also covers borders on the edge
      ring = rounded(area.inflate(6));

  static RRect rounded(Rect rect) =>
      RRect.fromRectAndRadius(rect, const Radius.circular(6));

  final RRect box;
  final RRect veil;
  final RRect ring;
}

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
    ('VÉ VIP', Offset(456, 120)),
    ('VÉ ĐỨNG', Offset(456, 370)),
    ('VÉ NGỒI', Offset(96, 620)),
    ('VÉ NGỒI', Offset(816, 620)),
  ];

  // Each zone is as wide as one half of the VIP block.
  static const _leftZone = Rect.fromLTWH(240, 400, 192, 392);
  static const _rightZone = Rect.fromLTWH(480, 400, 192, 392);

  /// Seats that have their own position (VIP and sitting).
  final List<Seat> seats;

  /// `seatRects[i]` is the area of `seats[i]`.
  final List<Rect> seatRects;

  final List<StandingZone> zones;

  /// `seatShapes[i]` and `zoneShapes[i]` draw `seats[i]` and `zones[i]`.
  late final List<MapShape> seatShapes = [
    for (final rect in seatRects) MapShape(rect),
  ];
  late final List<MapShape> zoneShapes = [
    for (final zone in zones) MapShape(zone.area),
  ];

  /// Every ticket on the map, seated and standing.
  Iterable<Seat> get tickets =>
      seats.followedBy(zones.expand((zone) => zone.tickets));

  /// Hit test: the seat drawn at [point] (map units), if any.
  Seat? seatAt(Offset point) {
    final index = seatRects.indexWhere((rect) => rect.contains(point));
    return index < 0 ? null : seats[index];
  }

  StandingZone? zoneAt(Offset point) =>
      zones.where((zone) => zone.area.contains(point)).firstOrNull;

  /// Where [ticket] is drawn: its own seat, or its whole standing zone.
  Rect areaOf(Seat ticket) => ticket.type == TicketType.standing
      ? _zoneOf(ticket).area
      : _seatRect(ticket);

  /// The prepared shape of [ticket]'s area.
  MapShape shapeOf(Seat ticket) => ticket.type == TicketType.standing
      ? zoneShapes[zones.indexOf(_zoneOf(ticket))]
      : seatShapes[seats.indexWhere((seat) => seat.id == ticket.id)];

  /// Name shown in the cart; the database id is the ticket code.
  String nameOf(Seat ticket) => switch (ticket.type) {
    TicketType.vip => 'Ghế VIP #${ticket.id}',
    TicketType.seated => 'Ghế ngồi #${ticket.id}',
    TicketType.standing => 'Vé đứng khu ${_zoneOf(ticket).name} #${ticket.id}',
  };

  StandingZone _zoneOf(Seat ticket) =>
      zones.firstWhere((zone) => zone.tickets.any((t) => t.id == ticket.id));

  static Rect _seatRect(Seat seat) =>
      Offset(seat.x!, seat.y!) & const Size.square(Seat.size);

  static StandingZone _zone(String name, Rect area, Iterable<Seat> tickets) => (
    name: name,
    area: area,
    tickets: List.unmodifiable(tickets),
    available: tickets.where((t) => t.status == SeatStatus.available).length,
  );
}
