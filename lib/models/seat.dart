/// Same order as TICKET_TYPE.Id (1, 2, 3).
enum TicketType { vip, seated, standing }

/// Stored status. "Selected" is app state, not database state.
enum SeatStatus { available, booked, locked }

class Seat {
  const Seat({
    required this.id,
    required this.type,
    required this.price,
    required this.x,
    required this.y,
    required this.status,
  });

  factory Seat.fromRow(Map<String, Object?> row) => Seat(
    id: row['Id'] as int,
    type: TicketType.values[(row['TypeId'] as int) - 1],
    price: (row['Price'] as num).toInt(),
    x: (row['X'] as num?)?.toDouble(),
    y: (row['Y'] as num?)?.toDouble(),
    status: SeatStatus.values.byName((row['Status'] as String).toLowerCase()),
  );

  /// Side of a seat in map units (grid step is 40).
  static const size = 32.0;

  final int id;
  final TicketType type;
  final int price;
  final double? x; // null for standing tickets
  final double? y;
  final SeatStatus status;
}
