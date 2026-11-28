import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Which map point is in the middle of the screen, and how far it is zoomed.
typedef MapCamera = ({Offset center, double zoom});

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
  MapCamera get camera => (center: _center, zoom: _zoom);

  /// The default camera: the whole map.
  MapCamera get homeCamera =>
      (center: mapSize.center(Offset.zero), zoom: minZoom);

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
    final before = camera;
    _zoom = clampDouble(_startZoom * pinch, minZoom, maxZoom);
    final fromMiddle = focal - viewport.center(Offset.zero);
    _center = _onMap(_anchor - fromMiddle / scaleFor(viewport));
    _notifyIfMoved(before);
  }

  /// Puts [point] (map units) in the middle of the screen.
  void focusOn(Offset point, double zoom) {
    final before = camera;
    _zoom = clampDouble(zoom, minZoom, maxZoom);
    _center = _onMap(point);
    _notifyIfMoved(before);
  }

  /// Places the camera [t] (0 to 1) of the way from [from] to [to].
  void moveBetween(MapCamera from, MapCamera to, double t) {
    final before = camera;
    _center = Offset.lerp(from.center, to.center, t)!;
    _zoom = lerpDouble(from.zoom, to.zoom, t)!;
    _notifyIfMoved(before);
  }

  /// No repaint when a gesture is stopped by a limit.
  void _notifyIfMoved(MapCamera before) {
    if (camera != before) notifyListeners();
  }

  /// The screen middle stays on the map, so the map can never be lost.
  Offset _onMap(Offset center) => Offset(
    clampDouble(center.dx, 0, mapSize.width),
    clampDouble(center.dy, 0, mapSize.height),
  );
}
