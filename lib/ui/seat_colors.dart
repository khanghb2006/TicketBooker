import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';

/// Colors shared by the map and its legend.
abstract final class SeatColors {
  static const booked = Color(0xFF57534E);
  static const locked = Colors.red;
  static const selected = Colors.pinkAccent;
  static const selectedBorder = Colors.white;
  static const focused = Colors.yellowAccent;

  /// Color of an available ticket.
  static Color available(TicketType type) => switch (type) {
    TicketType.vip => Colors.amber,
    TicketType.seated => Colors.blue,
    TicketType.standing => Colors.green,
  };
}
