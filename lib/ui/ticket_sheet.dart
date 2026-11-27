import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../state/map_view.dart';
import '../state/ticket_selection.dart';
import 'price_format.dart';
import 'seat_map_layout.dart';

/// Bottom sheet cart: a summary when collapsed, the ticket list when expanded.
class TicketSheet extends StatefulWidget {
  const TicketSheet({
    super.key,
    required this.layout,
    required this.view,
    required this.selection,
    required this.maxSize,
  });

  static const collapsedHeight = 64.0;

  final SeatMapLayout layout;
  final MapView view;
  final TicketSelection selection;

  /// Fraction of the available height the expanded sheet may cover.
  final double maxSize;

  @override
  State<TicketSheet> createState() => _TicketSheetState();
}

class _TicketSheetState extends State<TicketSheet> {
  static const _seatZoom = 3.0;
  static const _zoneZoom = 1.5;
  static const _duration = Duration(milliseconds: 250);

  final _sheet = DraggableScrollableController();

  // Set on every build from the sheet itself.
  late ScrollController _list;
  late double _minSize;

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _resize(double size) =>
      _sheet.animateTo(size, duration: _duration, curve: Curves.easeOut);

  void _toggleSize() {
    final isCollapsed = _sheet.size <= _minSize + 0.01;
    isCollapsed ? _resize(widget.maxSize) : _collapse();
  }

  void _collapse() {
    _list.jumpTo(0); // so the next drag expands the sheet again
    _resize(_minSize);
  }

  /// Moves the map to [ticket], highlights it and gets out of the way.
  void _show(Seat ticket) {
    widget.view.focusOn(
      widget.layout.areaOf(ticket).center,
      ticket.type == TicketType.standing ? _zoneZoom : _seatZoom,
    );
    widget.selection.focus(ticket);
    _collapse();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _minSize = (TicketSheet.collapsedHeight / constraints.maxHeight).clamp(
        0.0,
        widget.maxSize,
      );
      return DraggableScrollableSheet(
        controller: _sheet,
        initialChildSize: _minSize,
        minChildSize: _minSize,
        maxChildSize: widget.maxSize,
        snap: true,
        builder: _buildPanel,
      );
    },
  );

  Widget _buildPanel(BuildContext context, ScrollController list) {
    _list = list;
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    return Material(
      color: color,
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      // Rebuilds on every selection change, so map and cart always agree.
      child: ListenableBuilder(
        listenable: widget.selection,
        builder: (context, _) => CustomScrollView(
          controller: list,
          slivers: [
            PinnedHeaderSliver(
              child: Material(color: color, child: _buildSummary(context)),
            ),
            _buildTickets(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final selection = widget.selection;
    final style = Theme.of(context).textTheme.titleMedium;
    return InkWell(
      onTap: _toggleSize,
      child: SizedBox(
        height: TicketSheet.collapsedHeight,
        child: Column(
          children: [
            const _DragHandle(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Đã chọn ${selection.count}/'
                      '${TicketSelection.maxTickets} vé',
                      style: style,
                    ),
                    Text(formatPrice(selection.total), style: style),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTickets() {
    final tickets = widget.selection.tickets.toList();
    if (tickets.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Chưa có vé nào. Chạm vào sơ đồ để chọn.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: tickets.length,
      itemBuilder: (context, i) => _buildTicket(tickets[i]),
    );
  }

  Widget _buildTicket(Seat ticket) => ListTile(
    key: ValueKey(ticket.id),
    selected: widget.selection.focused?.id == ticket.id,
    title: Text(widget.layout.nameOf(ticket)),
    subtitle: Text('Đang chọn · ${formatPrice(ticket.price)}'),
    onTap: () => _show(ticket),
    trailing: IconButton(
      tooltip: 'Xóa vé',
      icon: const Icon(Icons.delete_outline),
      onPressed: () => widget.selection.remove(ticket),
    ),
  );
}

/// The small bar that hints the sheet can be dragged.
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 4,
    margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.outline,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}
