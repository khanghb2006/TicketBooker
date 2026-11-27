import 'package:material_ui/material_ui.dart';

import '../state/map_view.dart';

/// Glides the camera back to the whole map. Tickets and filter are untouched.
class ResetViewButton extends StatefulWidget {
  const ResetViewButton({super.key, required this.view});

  final MapView view;

  @override
  State<ResetViewButton> createState() => _ResetViewButtonState();
}

class _ResetViewButtonState extends State<ResetViewButton>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  )..addListener(_step);

  late MapCamera _start;
  late MapCamera _last; // where the previous frame left the camera

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _reset() {
    _start = _last = widget.view.camera;
    _animation.forward(from: 0);
  }

  void _step() {
    final view = widget.view;
    // Someone else moved the map (a finger, the cart): let them win.
    if (view.camera != _last) return _animation.stop();

    final t = Curves.easeInOut.transform(_animation.value);
    view.moveBetween(_start, view.homeCamera, t);
    _last = view.camera;
  }

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: 'Reset View',
    icon: const Icon(Icons.center_focus_strong),
    onPressed: _reset,
  );
}
