import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Camera of the map: how far it is zoomed and which map point is centered.
class MapView extends ChangeNotifier {
  MapView(this.mapSize) : _center = mapSize.center(Offset.zero);

  static const minZoom = 1.0; // the whole map fits
  static const maxZoom = 5.0;

  final Size mapSize;

  double _zoom = minZoom;
  Offset _center; // in map units, so it survives a screen rotation

  // Captured when a gesture starts.
  double _startZoom = minZoom;
  Offset _anchor = Offset.zero; // map point under the fingers

  double get zoom => _zoom;

  /// Screen pixels per map unit.
  double scaleFor(Size viewport) =>
      _zoom *
      min(viewport.width / mapSize.width, viewport.height / mapSize.height);

  Offset toScreen(Offset point, Size viewport) =>
      (point - _center) * scaleFor(viewport) + viewport.center(Offset.zero);

  /// Exact inverse of [toScreen].
  Offset toWorld(Offset point, Size viewport) =>
      (point - viewport.center(Offset.zero)) / scaleFor(viewport) + _center;

  void startGesture(Offset focal, Size viewport) {
    _startZoom = _zoom;
    _anchor = toWorld(focal, viewport);
  }

  /// Handles pan and pinch: keeps the anchor under the focal point.
  void updateGesture(Offset focal, double pinch, Size viewport) {
    _zoom = clampDouble(_startZoom * pinch, minZoom, maxZoom);
    final fromMiddle = focal - viewport.center(Offset.zero);
    _center = _onMap(_anchor - fromMiddle / scaleFor(viewport));
    notifyListeners();
  }

  /// Puts [point] (map units) in the middle of the screen.
  void focusOn(Offset point, double zoom) {
    _zoom = clampDouble(zoom, minZoom, maxZoom);
    _center = _onMap(point);
    notifyListeners();
  }

  /// The screen middle stays on the map, so the map can never be lost.
  Offset _onMap(Offset center) => Offset(
    clampDouble(center.dx, 0, mapSize.width),
    clampDouble(center.dy, 0, mapSize.height),
  );
}
