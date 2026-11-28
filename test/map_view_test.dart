import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_booker/state/map_view.dart';

void main() {
  const map = Size(900, 800);
  const viewport = Size(400, 400);

  /// Passes if two points are the same, ignoring rounding errors.
  void expectNear(Offset actual, Offset expected) =>
      expect((actual - expected).distance, lessThan(0.001));

  /// A view that has been zoomed and moved away from the default.
  MapView movedView() => MapView(map)
    ..startGesture(const Offset(100, 150), viewport)
    ..updateGesture(const Offset(130, 120), 2.5, viewport);

  test('screen to world and back returns the same point', () {
    final view = movedView();
    const point = Offset(37, 311);

    expectNear(view.toScreen(view.toWorld(point, viewport), viewport), point);
  });

  test('zoom keeps the map point under the fingers', () {
    final view = movedView();
    const focal = Offset(180, 220);
    final before = view.toWorld(focal, viewport);

    view
      ..startGesture(focal, viewport)
      ..updateGesture(focal, 1.4, viewport);

    expectNear(view.toWorld(focal, viewport), before);
  });

  test('zoom stays inside its limits', () {
    final view = MapView(map)..startGesture(Offset.zero, viewport);

    view.updateGesture(Offset.zero, 100, viewport);
    expect(view.zoom, MapView.maxZoom);

    view.updateGesture(Offset.zero, 0.01, viewport);
    expect(view.zoom, MapView.minZoom);
  });

  test('pan cannot push the map off the screen', () {
    final view = MapView(map)
      ..startGesture(Offset.zero, viewport)
      ..updateGesture(const Offset(99999, 99999), 1, viewport);

    // At most the top-left corner of the map reaches the screen middle.
    expectNear(
      view.toScreen(Offset.zero, viewport),
      viewport.center(Offset.zero),
    );
  });

  test('listeners hear nothing while a limit holds the view still', () {
    final view = MapView(map);
    var repaints = 0;
    view.addListener(() => repaints++);

    // Already fully zoomed out and centered: pinching in changes nothing.
    view
      ..startGesture(viewport.center(Offset.zero), viewport)
      ..updateGesture(viewport.center(Offset.zero), 0.5, viewport);
    expect(repaints, 0);

    view.updateGesture(viewport.center(Offset.zero), 2, viewport);
    expect(repaints, 1);
  });
}
