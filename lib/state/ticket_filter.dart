import 'package:flutter/foundation.dart';

import '../models/seat.dart';
import 'ticket_selection.dart';

/// What a ticket looks like right now: stored status, or picked by the user.
enum FilterStatus { available, selected, booked, locked }

/// Which tickets stay highlighted. An empty group means "any".
class TicketFilter extends ChangeNotifier {
  final _types = <TicketType>{};
  final _statuses = <FilterStatus>{};

  Set<TicketType> get types => Set.unmodifiable(_types);
  Set<FilterStatus> get statuses => Set.unmodifiable(_statuses);
  bool get isActive => _types.isNotEmpty || _statuses.isNotEmpty;

  /// Must pass both groups: one of the types and one of the statuses.
  bool matches(Seat seat, TicketSelection selection) =>
      (_types.isEmpty || _types.contains(seat.type)) &&
      (_statuses.isEmpty || _statuses.contains(_statusOf(seat, selection)));

  void toggleType(TicketType type) => _toggle(_types, type);

  void toggleStatus(FilterStatus status) => _toggle(_statuses, status);

  void clear() {
    if (!isActive) return;
    _types.clear();
    _statuses.clear();
    notifyListeners();
  }

  void _toggle<T>(Set<T> group, T value) {
    if (!group.remove(value)) group.add(value);
    notifyListeners();
  }

  static FilterStatus _statusOf(Seat seat, TicketSelection selection) {
    if (selection.contains(seat)) return FilterStatus.selected;
    return switch (seat.status) {
      SeatStatus.available => FilterStatus.available,
      SeatStatus.booked => FilterStatus.booked,
      SeatStatus.locked => FilterStatus.locked,
    };
  }
}
