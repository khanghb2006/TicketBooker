import 'package:material_ui/material_ui.dart';

import '../models/seat.dart';
import 'seat_colors.dart';
import 'seat_map_layout.dart';
import '../state/map_view.dart';

/// Draws the whole venue on a single canvas.
class SeatMapPainter extends CustomPainter {
  SeatMapPainter(this.layout, this.view) : super(repaint: view);

  final MapView view;
  final SeatMapLayout layout;

  static const _corner = Radius.circular(6);
  static const _fontSize = 28.0;
  static const _zoneFontSize = 72.0;
  static const _counterFontSize = 40.0;

  // Distance from the zone center to the letter and to the counter
  static const _zoneTextGap = 35.0;

  // Paints are created once and reused on every frame.
  static final _stagePaint = Paint()..color = Colors.blueGrey.shade200;
  static final _bookedPaint = Paint()..color = SeatColors.booked;
  static final _lockedPaint = Paint()
    ..color = SeatColors.locked
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;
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
        _textPainter('${zone.available}/${zone.total}', _counterFontSize),
        zone.area.center.translate(0, _zoneTextGap),
      ),
    ],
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
    _drawTexts(canvas); // last, so text stays on top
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
      _drawBox(canvas, layout.seatRects[i], _paintFor(layout.seats[i]));
    }
  }

  /// A zone turns grey when it is sold out.
  void _drawZones(Canvas canvas) {
    for (final zone in layout.zones) {
      final paint = zone.available > 0
          ? _availablePaints[TicketType.standing]!
          : _bookedPaint;
      _drawBox(canvas, zone.area, paint);
    }
  }

  void _drawBox(Canvas canvas, Rect rect, Paint paint) =>
      canvas.drawRRect(RRect.fromRectAndRadius(rect, _corner), paint);

  void _drawTexts(Canvas canvas) {
    for (final (text, center) in _texts) {
      text.paint(canvas, center - text.size.center(Offset.zero));
    }
  }

  Paint _paintFor(Seat seat) => switch (seat.status) {
    SeatStatus.available => _availablePaints[seat.type]!,
    SeatStatus.booked => _bookedPaint,
    SeatStatus.locked => _lockedPaint,
  };

  @override
  bool shouldRepaint(SeatMapPainter oldDelegate) =>
      oldDelegate.layout != layout || oldDelegate.view != view;
}
