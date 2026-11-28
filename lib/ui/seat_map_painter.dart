import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import '../state/map_view.dart';
import '../state/ticket_filter.dart';
import '../state/ticket_selection.dart';
import 'app_theme.dart';
import 'seat_colors.dart';
import 'seat_map_layout.dart';

/// Draws the whole venue on a single canvas.
class SeatMapPainter extends CustomPainter {
  /// Repaints when the camera, selection or filter changes, without
  /// rebuilding widgets.
  SeatMapPainter(this.layout, this.view, this.selection, this.filter)
    : super(repaint: Listenable.merge([view, selection, filter]));

  final SeatMapLayout layout;
  final MapView view;
  final TicketSelection selection;
  final TicketFilter filter;

  static const _fontSize = 28.0;
  static const _zoneFontSize = 72.0;
  static const _counterFontSize = 40.0;

  // Distance from the zone center to the letter and to the counter
  static const _zoneTextGap = 35.0;
  static const _badgeGap = 110.0;
  static const _badgeSize = Size(160, 60);

  // Paints and shapes are created once and reused on every frame.
  static final _stage = MapShape.rounded(SeatMapLayout.stage);
  static final _stagePaint = Paint()..color = Colors.blueGrey.shade200;
  static final _bookedPaint = Paint()..color = SeatColors.booked;
  static final _lockedPaint = Paint()
    ..color = SeatColors.locked
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;
  static final _selectedPaint = Paint()..color = SeatColors.selected;
  static final _selectedBorderPaint = Paint()
    ..color = SeatColors.selectedBorder
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;
  static final _focusPaint = Paint()
    ..color = SeatColors.focused
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6;
  // A veil of the background color fades whatever the filter excludes.
  static final _dimPaint = Paint()
    ..color = AppTheme.background.withValues(alpha: 0.82);
  static final _availablePaints = {
    for (final type in TicketType.values)
      type: Paint()..color = SeatColors.available(type),
  };

  // Text layout is expensive: done once per painter, not on every frame.
  late final List<(TextPainter, Offset)> _texts = [
    for (final (text, center) in SeatMapLayout.labels)
      (_textPainter(text), center),
    for (final zone in layout.zones) ...[
      (
        _textPainter(zone.name, _zoneFontSize),
        zone.area.center.translate(0, -_zoneTextGap),
      ),
      (
        _textPainter(
          '${zone.available}/${zone.tickets.length}',
          _counterFontSize,
        ),
        zone.area.center.translate(0, _zoneTextGap),
      ),
    ],
  ];

  // One text per possible count, so paint() never has to lay text out.
  late final List<TextPainter> _badgeTexts = [
    for (var n = 1; n <= TicketSelection.maxTickets; n++)
      _textPainter('Chọn $n', _counterFontSize),
  ];

  /// Center and box of the count badge of each zone.
  late final List<(Offset, RRect)> _badges = [
    for (final zone in layout.zones)
      _badge(zone.area.center.translate(0, _badgeGap)),
  ];

  static (Offset, RRect) _badge(Offset center) {
    final rect = Rect.fromCenter(
      center: center,
      width: _badgeSize.width,
      height: _badgeSize.height,
    );
    return (center, MapShape.rounded(rect));
  }

  static TextPainter _textPainter(String text, [double size = _fontSize]) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.white,
            fontSize: size,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    _applyView(canvas, size);
    canvas.drawRRect(_stage, _stagePaint);
    _drawSeats(canvas);
    _drawZones(canvas);
    _drawTexts(canvas); // after the boxes, so text stays on top
    _drawDimmed(canvas); // after the text, so a faded zone fades whole
    _drawFocus(canvas);
  }

  /// Moves the canvas into map units, as seen by [view].
  void _applyView(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size); // never draw over other widgets
    final origin = view.toScreen(Offset.zero, size);
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(view.scaleFor(size));
  }

  void _drawSeats(Canvas canvas) {
    for (var i = 0; i < layout.seats.length; i++) {
      final seat = layout.seats[i];
      final box = layout.seatShapes[i].box;
      if (selection.contains(seat)) {
        _drawSelected(canvas, box);
      } else {
        canvas.drawRRect(box, _paintFor(seat));
      }
    }
  }

  void _drawSelected(Canvas canvas, RRect box) {
    canvas.drawRRect(box, _selectedPaint);
    canvas.drawRRect(box, _selectedBorderPaint);
  }

  /// A zone turns grey when sold out and shows the chosen count.
  void _drawZones(Canvas canvas) {
    for (var i = 0; i < layout.zones.length; i++) {
      final paint = layout.zones[i].available > 0
          ? _availablePaints[TicketType.standing]!
          : _bookedPaint;
      canvas.drawRRect(layout.zoneShapes[i].box, paint);
      _drawBadge(canvas, i);
    }
  }

  /// Outlines zone [i] when it has selected tickets.
  void _drawBadge(Canvas canvas, int i) {
    final count = selection.countIn(layout.zones[i].tickets);
    if (count == 0) return;

    final (center, badge) = _badges[i];
    canvas.drawRRect(layout.zoneShapes[i].box, _selectedBorderPaint);
    _drawSelected(canvas, badge);
    _drawText(canvas, _badgeTexts[count - 1], center);
  }

  /// Fades seats that do not match, and zones without any matching ticket.
  void _drawDimmed(Canvas canvas) {
    if (!filter.isActive) return;
    bool matches(Seat seat) => filter.matches(seat, selection);

    for (var i = 0; i < layout.seats.length; i++) {
      if (!matches(layout.seats[i])) {
        canvas.drawRRect(layout.seatShapes[i].veil, _dimPaint);
      }
    }
    for (var i = 0; i < layout.zones.length; i++) {
      if (!layout.zones[i].tickets.any(matches)) {
        canvas.drawRRect(layout.zoneShapes[i].veil, _dimPaint);
      }
    }
  }

  /// Rings the ticket picked in the cart.
  void _drawFocus(Canvas canvas) {
    final ticket = selection.focused;
    if (ticket == null) return;
    canvas.drawRRect(layout.shapeOf(ticket).ring, _focusPaint);
  }

  void _drawTexts(Canvas canvas) {
    for (final (text, center) in _texts) {
      _drawText(canvas, text, center);
    }
  }

  void _drawText(Canvas canvas, TextPainter text, Offset center) =>
      text.paint(canvas, center - text.size.center(Offset.zero));

  Paint _paintFor(Seat seat) => switch (seat.status) {
    SeatStatus.available => _availablePaints[seat.type]!,
    SeatStatus.booked => _bookedPaint,
    SeatStatus.locked => _lockedPaint,
  };

  @override
  bool shouldRepaint(SeatMapPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.view != view ||
      oldDelegate.selection != selection ||
      oldDelegate.filter != filter;
}
