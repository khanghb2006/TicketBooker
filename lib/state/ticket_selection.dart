import 'package:flutter/foundation.dart';

import '../models/seat.dart';

enum ToggleResult { selected, deselected, unavailable, limitReached }

/// Tickets the user is choosing. App state only, never stored in the database.
class TicketSelection extends ChangeNotifier {
  static const maxTickets = 5; // per customer per city

  final _tickets = <int, Seat>{}; // by id, in the order they were picked
  Seat? _focused;

  Iterable<Seat> get tickets => _tickets.values;
  int get count => _tickets.length;
  int get total => tickets.fold(0, (sum, seat) => sum + seat.price);
  bool get isFull => count >= maxTickets;
  bool contains(Seat seat) => _tickets.containsKey(seat.id);

  /// The selected ticket to highlight on the map, if any.
  Seat? get focused => _focused;

  /// How many of [seats] are selected.
  int countIn(Iterable<Seat> seats) => seats.where(contains).length;

  /// Selects a free ticket, or deselects a selected one.
  ToggleResult toggle(Seat seat) {
    if (contains(seat)) {
      remove(seat);
      return ToggleResult.deselected;
    }
    if (seat.status != SeatStatus.available) return ToggleResult.unavailable;
    if (isFull) return ToggleResult.limitReached;
    _tickets[seat.id] = seat;
    notifyListeners();
    return ToggleResult.selected;
  }

  void remove(Seat seat) {
    if (_tickets.remove(seat.id) == null) return;
    if (_focused?.id == seat.id) _focused = null;
    notifyListeners();
  }

  void focus(Seat seat) {
    if (!contains(seat) || _focused?.id == seat.id) return;
    _focused = seat;
    notifyListeners();
  }

  // Standing tickets have no position: any free one in the zone will do.

  bool canAddFrom(Iterable<Seat> pool) => !isFull && _nextFree(pool) != null;

  void addFrom(Iterable<Seat> pool) {
    final seat = _nextFree(pool);
    if (seat != null) toggle(seat);
  }

  void removeFrom(Iterable<Seat> pool) {
    final seat = pool.where(contains).lastOrNull;
    if (seat != null) remove(seat);
  }

  void clear() {
    if (_tickets.isEmpty) return;
    _tickets.clear();
    _focused = null;
    notifyListeners();
  }

  Seat? _nextFree(Iterable<Seat> pool) => pool
      .where((s) => s.status == SeatStatus.available && !contains(s))
      .firstOrNull;
}
