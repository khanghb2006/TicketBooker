import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../state/map_view.dart';
import '../state/ticket_filter.dart';
import '../state/ticket_selection.dart';
import 'seat_map_layout.dart';
import 'seat_map_painter.dart';
import 'zone_dialog.dart';

/// The interactive map: pans, zooms and selects tickets.
class SeatMap extends StatelessWidget {
  const SeatMap({
    super.key,
    required this.layout,
    required this.view,
    required this.selection,
    required this.filter,
  });

  final SeatMapLayout layout;
  final MapView view;
  final TicketSelection selection;
  final TicketFilter filter;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      _buildMap(),
      ListenableBuilder(
        listenable: Listenable.merge([filter, selection]),
        builder: _buildEmptyNotice,
      ),
    ],
  );

  Widget _buildMap() => LayoutBuilder(
    builder: (context, constraints) {
      final viewport = constraints.biggest;
      return GestureDetector(
        // One finger pans, two fingers pinch: both are scale gestures.
        onScaleStart: (details) =>
            view.startGesture(details.localFocalPoint, viewport),
        onScaleUpdate: (details) => view.updateGesture(
          details.localFocalPoint,
          details.scale,
          viewport,
        ),
        onTapUp: (details) =>
            _tap(context, view.toWorld(details.localPosition, viewport)),
        // Own layer: repainting the map leaves the rest of the screen alone.
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: SeatMapPainter(layout, view, selection, filter),
          ),
        ),
      );
    },
  );

  /// Tells the user the filter matches nothing; touches pass through it.
  Widget _buildEmptyNotice(BuildContext context, Widget? _) {
    final hasResult = layout.tickets.any(
      (seat) => filter.matches(seat, selection),
    );
    if (hasResult) return const SizedBox.shrink();
    return const IgnorePointer(
      child: Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Không có vé nào phù hợp'),
          ),
        ),
      ),
    );
  }

  /// [point] is in map units, so zoom and pan are already accounted for.
  void _tap(BuildContext context, Offset point) {
    final seat = layout.seatAt(point);
    if (seat != null) return _toggle(context, seat);

    final zone = layout.zoneAt(point);
    if (zone != null) {
      showDialog<void>(
        context: context,
        builder: (_) => ZoneDialog(zone: zone, selection: selection),
      );
    }
  }

  /// Toggles one seat and explains why when nothing happens.
  void _toggle(BuildContext context, Seat seat) {
    final message = switch (selection.toggle(seat)) {
      ToggleResult.selected || ToggleResult.deselected => null,
      ToggleResult.limitReached =>
        'Chỉ được chọn tối đa ${TicketSelection.maxTickets} vé',
      ToggleResult.unavailable =>
        seat.status == SeatStatus.locked
            ? 'Ghế đang bị khóa'
            : 'Ghế đã được đặt',
    };
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
