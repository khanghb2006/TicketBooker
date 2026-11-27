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

  static const _corner = Radius.circular(6);
  static const _fontSize = 28.0;
  static const _zoneFontSize = 72.0;
  static const _counterFontSize = 40.0;

  // Distance from the zone center to the letter and to the counter
  static const _zoneTextGap = 35.0;
  static const _badgeGap = 110.0;
  static const _badgeSize = Size(160, 60);

  // Paints are created once and reused on every frame.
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
    _drawBox(canvas, SeatMapLayout.stage, _stagePaint);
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
      final rect = layout.seatRects[i];
      if (selection.contains(seat)) {
        _drawSelected(canvas, rect);
      } else {
        _drawBox(canvas, rect, _paintFor(seat));
      }
    }
  }

  void _drawSelected(Canvas canvas, Rect rect) {
    _drawBox(canvas, rect, _selectedPaint);
    _drawBox(canvas, rect, _selectedBorderPaint);
  }

  /// A zone turns grey when sold out and shows the chosen count.
  void _drawZones(Canvas canvas) {
    for (final zone in layout.zones) {
      final paint = zone.available > 0
          ? _availablePaints[TicketType.standing]!
          : _bookedPaint;
      _drawBox(canvas, zone.area, paint);
      _drawBadge(canvas, zone);
    }
  }

  /// Outlines a zone that has selected tickets.
  void _drawBadge(Canvas canvas, StandingZone zone) {
    final count = selection.countIn(zone.tickets);
    if (count == 0) return;

    final center = zone.area.center.translate(0, _badgeGap);
    _drawBox(canvas, zone.area, _selectedBorderPaint);
    _drawSelected(
      canvas,
      Rect.fromCenter(
        center: center,
        width: _badgeSize.width,
        height: _badgeSize.height,
      ),
    );
    _drawText(canvas, _badgeTexts[count - 1], center);
  }

  /// Fades seats that do not match, and zones without any matching ticket.
  void _drawDimmed(Canvas canvas) {
    if (!filter.isActive) return;
    bool matches(Seat seat) => filter.matches(seat, selection);

    for (var i = 0; i < layout.seats.length; i++) {
      if (!matches(layout.seats[i])) _dim(canvas, layout.seatRects[i]);
    }
    for (final zone in layout.zones) {
      if (!zone.tickets.any(matches)) _dim(canvas, zone.area);
    }
  }

  // Slightly larger, to cover borders drawn on the edge.
  void _dim(Canvas canvas, Rect rect) =>
      _drawBox(canvas, rect.inflate(2), _dimPaint);

  /// Rings the ticket picked in the cart.
  void _drawFocus(Canvas canvas) {
    final ticket = selection.focused;
    if (ticket == null) return;
    _drawBox(canvas, layout.areaOf(ticket).inflate(6), _focusPaint);
  }

  void _drawBox(Canvas canvas, Rect rect, Paint paint) =>
      canvas.drawRRect(RRect.fromRectAndRadius(rect, _corner), paint);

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
