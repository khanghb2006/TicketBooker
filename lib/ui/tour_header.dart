import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Band logo and show title at the top of the screen.
class TourHeader extends StatelessWidget {
  const TourHeader({super.key, required this.venue});

  final String venue;

  @override
  Widget build(BuildContext context) {
    // Landscape is short, so the logo and title sit side by side.
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light, // white status bar icons
      child: Container(
        width: double.infinity,
        color: AppTheme.background,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Flex(
              direction: isLandscape ? Axis.horizontal : Axis.vertical,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: isLandscape ? 24 : 4,
              children: [_buildLogo(), _buildTitle()],
            ),
          ),
        ),
      ),
    );
  }

  /// The logo file is square: cover crops it to a banner around the name.
  Widget _buildLogo() => Image.asset(
    'assets/images/logo.png',
    width: 180,
    height: 64,
    fit: BoxFit.cover,
    semanticLabel: 'The Cassette',
  );

  Widget _buildTitle() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text(
        'CỬA TIỆM ĐỒNG HỒ',
        style: TextStyle(
          color: AppTheme.gold,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      const Text(
        '2025 TOUR',
        style: TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 6),
      ),
      const SizedBox(height: 6),
      Text(venue, style: const TextStyle(color: Colors.white, fontSize: 14)),
    ],
  );
}
