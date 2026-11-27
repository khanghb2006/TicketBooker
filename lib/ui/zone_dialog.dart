import 'package:material_ui/material_ui.dart';

import '../state/ticket_selection.dart';
import 'seat_map_layout.dart';

/// Chooses how many tickets to take from one standing zone.
class ZoneDialog extends StatelessWidget {
  const ZoneDialog({super.key, required this.zone, required this.selection});

  final StandingZone zone;
  final TicketSelection selection;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true, // landscape screens are short
    title: Text('Khu đứng ${zone.name}'),
    content: ListenableBuilder(
      listenable: selection,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Còn ${zone.available}/${zone.tickets.length} vé'),
          const SizedBox(height: 12),
          _buildCounter(context),
          if (selection.isFull)
            const Text('Đã đạt tối đa ${TicketSelection.maxTickets} vé'),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Xong'),
      ),
    ],
  );

  /// A disabled button means that direction is not possible.
  Widget _buildCounter(BuildContext context) {
    final count = selection.countIn(zone.tickets);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 16,
      children: [
        IconButton.filledTonal(
          tooltip: 'Bớt vé',
          icon: const Icon(Icons.remove),
          onPressed: count > 0
              ? () => selection.removeFrom(zone.tickets)
              : null,
        ),
        Text('$count', style: Theme.of(context).textTheme.headlineMedium),
        IconButton.filledTonal(
          tooltip: 'Thêm vé',
          icon: const Icon(Icons.add),
          onPressed: selection.canAddFrom(zone.tickets)
              ? () => selection.addFrom(zone.tickets)
              : null,
        ),
      ],
    );
  }
}
