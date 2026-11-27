import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../state/map_view.dart';
import '../state/ticket_filter.dart';
import '../state/ticket_selection.dart';
import 'reset_view_button.dart';
import 'seat_map_layout.dart';

/// Filter menu, the applied conditions and Reset View, above the map.
class MapToolbar extends StatelessWidget {
  const MapToolbar({
    super.key,
    required this.layout,
    required this.view,
    required this.selection,
    required this.filter,
  });

  static const _typeNames = {
    TicketType.vip: 'VIP',
    TicketType.seated: 'Ngồi',
    TicketType.standing: 'Đứng',
  };

  static const _statusNames = {
    FilterStatus.available: 'Còn trống',
    FilterStatus.selected: 'Đang chọn',
    FilterStatus.booked: 'Đã đặt',
    FilterStatus.locked: 'Bị khóa',
  };

  final SeatMapLayout layout;
  final MapView view;
  final TicketSelection selection;
  final TicketFilter filter;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      ListenableBuilder(listenable: filter, builder: _buildMenu),
      Expanded(
        // The count also changes when tickets are selected.
        child: ListenableBuilder(
          listenable: Listenable.merge([filter, selection]),
          builder: _buildCondition,
        ),
      ),
      ResetViewButton(view: view),
    ],
  );

  Widget _buildMenu(BuildContext context, Widget? _) => MenuAnchor(
    menuChildren: [
      _heading(context, 'Hạng vé'),
      for (final MapEntry(key: type, value: name) in _typeNames.entries)
        _option(
          name,
          filter.types.contains(type),
          () => filter.toggleType(type),
        ),
      _heading(context, 'Trạng thái'),
      for (final MapEntry(key: status, value: name) in _statusNames.entries)
        _option(
          name,
          filter.statuses.contains(status),
          () => filter.toggleStatus(status),
        ),
    ],
    builder: (context, menu, _) => IconButton.filledTonal(
      tooltip: 'Lọc',
      icon: const Icon(Icons.filter_list),
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
    ),
  );

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );

  Widget _option(String label, bool isOn, VoidCallback onToggle) =>
      CheckboxMenuButton(
        value: isOn,
        closeOnActivate: false, // several conditions can be picked in a row
        onChanged: (_) => onToggle(),
        child: Text(label),
      );

  /// The applied conditions and how many tickets match them.
  Widget _buildCondition(BuildContext context, Widget? _) {
    if (!filter.isActive) return const Text('Đang hiện tất cả vé');

    final names = [
      for (final type in filter.types) _typeNames[type],
      for (final status in filter.statuses) _statusNames[status],
    ].join(', ');
    final count = layout.tickets
        .where((seat) => filter.matches(seat, selection))
        .length;
    return Align(
      alignment: Alignment.centerLeft,
      child: InputChip(
        label: Text('$count vé · $names', overflow: TextOverflow.ellipsis),
        deleteButtonTooltipMessage: 'Xóa lọc',
        onDeleted: filter.clear,
      ),
    );
  }
}
