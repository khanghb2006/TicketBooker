import 'package:flutter/foundation.dart';

import '../models/seat.dart';

enum ToggleResult { selected, deselected, unavailable, limitReached }

/// Tickets the user is choosing. App state only, never stored in the database.
class TicketSelection extends ChangeNotifier {
  static const maxTickets = 5; // per customer per city

  final _ids = <int>{};

  int get count => _ids.length;
  bool get isFull => count >= maxTickets;
  bool contains(Seat seat) => _ids.contains(seat.id);

  /// How many of [seats] are selected.
  int countIn(Iterable<Seat> seats) => seats.where(contains).length;

  /// Selects a free ticket, or deselects a selected one.
  ToggleResult toggle(Seat seat) {
    if (_ids.remove(seat.id)) {
      notifyListeners();
      return ToggleResult.deselected;
    }
    if (seat.status != SeatStatus.available) return ToggleResult.unavailable;
    if (isFull) return ToggleResult.limitReached;
    _ids.add(seat.id);
    notifyListeners();
    return ToggleResult.selected;
  }

  // Standing tickets have no position: any free one in the zone will do.

  bool canAddFrom(Iterable<Seat> pool) => !isFull && _nextFree(pool) != null;

  void addFrom(Iterable<Seat> pool) {
    final seat = _nextFree(pool);
    if (seat != null) toggle(seat);
  }

  void removeFrom(Iterable<Seat> pool) {
    final seat = pool.where(contains).lastOrNull;
    if (seat != null) toggle(seat);
  }

  void clear() {
    if (_ids.isEmpty) return;
    _ids.clear();
    notifyListeners();
  }

  Seat? _nextFree(Iterable<Seat> pool) => pool
      .where((s) => s.status == SeatStatus.available && !contains(s))
      .firstOrNull;
}
