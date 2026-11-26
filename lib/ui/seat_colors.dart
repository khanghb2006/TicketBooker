import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';

/// Colors shared by the map and its legend.
abstract final class SeatColors {
  static const booked = Color(0xFFBDBDBD);
  static const locked = Colors.red;

  /// Color of an available ticket.
  static Color available(TicketType type) => switch (type) {
    TicketType.vip => Colors.amber,
    TicketType.seated => Colors.blue,
    TicketType.standing => Colors.green,
  };
}
