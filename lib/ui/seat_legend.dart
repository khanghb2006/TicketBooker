import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import 'seat_colors.dart';

/// Explains what each color on the map means.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  static const _boxSize = 16.0;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        _filled('VIP còn', SeatColors.available(TicketType.vip)),
        _filled('Ngồi còn', SeatColors.available(TicketType.seated)),
        _filled('Đứng còn', SeatColors.available(TicketType.standing)),
        _item(
          'Đang chọn',
          BoxDecoration(
            color: SeatColors.selected,
            border: Border.all(color: SeatColors.selectedBorder, width: 2),
          ),
        ),
        _item(
          'Đang xem',
          BoxDecoration(
            border: Border.all(color: SeatColors.focused, width: 3),
          ),
        ),
        _filled('Hết / đã đặt', SeatColors.booked),
        _item(
          'Bị khóa',
          BoxDecoration(border: Border.all(color: SeatColors.locked, width: 2)),
        ),
        _filled(
          'Bị lọc',
          SeatColors.available(TicketType.seated).withValues(alpha: 0.18),
        ),
      ],
    );
  }

  Widget _filled(String label, Color color) =>
      _item(label, BoxDecoration(color: color));

  /// One color sample followed by its meaning.
  Widget _item(String label, BoxDecoration decoration) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: _boxSize, height: _boxSize, decoration: decoration),
      const SizedBox(width: 6),
      Text(label),
    ],
  );
}
