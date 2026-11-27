import 'package:material_ui/material_ui.dart';

import '../data/ticket_database.dart';
import '../state/map_view.dart';
import '../state/ticket_selection.dart';
import 'seat_legend.dart';
import 'seat_map.dart';
import 'seat_map_layout.dart';
import 'ticket_policy.dart';
import 'ticket_sheet.dart';
import 'tour_header.dart';

/// Seat map of one city, with a city selector at the bottom.
class SeatMapScreen extends StatefulWidget {
  const SeatMapScreen({super.key, required this.database});

  final TicketDatabase database;

  @override
  State<SeatMapScreen> createState() => _SeatMapScreenState();
}

class _SeatMapScreenState extends State<SeatMapScreen> {
  // Ids match the CITY table in seed.sql.
  static const _cities = [
    (id: 79, name: 'Hồ Chí Minh', showTime: '17:00 28/11'),
    (id: 1, name: 'Hà Nội', showTime: '17:00 05/12'),
    (id: 48, name: 'Đà Nẵng', showTime: '17:00 12/12'),
  ];

  var _selected = 0;

  // Both live in the state, so they survive a screen rotation.
  final _view = MapView(SeatMapLayout.size);
  final _selection = TicketSelection();

  // Kept in state so rebuilding the UI does not query the database again.
  late Future<SeatMapLayout> _layout = _loadLayout();

  Future<SeatMapLayout> _loadLayout() async =>
      SeatMapLayout(await widget.database.seats(_cities[_selected].id));

  @override
  void dispose() {
    _view.dispose();
    _selection.dispose();
    super.dispose();
  }

  void _selectCity(int index) {
    if (index == _selected) return;
    _selection.clear(); // each city is a different show
    setState(() {
      _selected = index;
      _layout = _loadLayout();
    });
  }

  @override
  Widget build(BuildContext context) {
    final city = _cities[_selected];
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      body: SafeArea(
        // In portrait the header draws behind the status bar itself.
        top: isLandscape,
        bottom: false,
        child: Column(
          children: [
            // Landscape is short: the map gets the header's space.
            if (!isLandscape)
              TourHeader(venue: '${city.name} (${city.showTime})'),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildContent(isLandscape),
                  _buildSheet(isLandscape),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: _selectCity,
        destinations: [
          for (final city in _cities)
            NavigationDestination(
              icon: const Icon(Icons.location_city),
              label: city.name,
            ),
        ],
      ),
    );
  }

  /// Map and policy: stacked in portrait, side by side in landscape.
  Widget _buildContent(bool isLandscape) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Flex(
        direction: isLandscape ? Axis.horizontal : Axis.vertical,
        spacing: 16,
        children: [
          Expanded(flex: 3, child: _buildMapWithLegend()),
          const Expanded(
            flex: 2,
            child: TicketPolicy(bottomInset: TicketSheet.collapsedHeight),
          ),
        ],
      ),
    );
  }

  /// The cart floats over the content. In landscape it only covers the policy
  /// side, so the map stays fully visible.
  Widget _buildSheet(bool isLandscape) => FractionallySizedBox(
    alignment: Alignment.centerRight,
    widthFactor: isLandscape ? 0.4 : 1,
    child: FutureBuilder(
      key: ValueKey(_selected),
      future: _layout,
      builder: (context, snapshot) {
        final layout = snapshot.data;
        if (layout == null) return const SizedBox.shrink();
        return TicketSheet(
          key: ValueKey(isLandscape), // starts collapsed after a rotation
          layout: layout,
          view: _view,
          selection: _selection,
          maxSize: isLandscape ? 1 : 0.6,
        );
      },
    ),
  );

  Widget _buildMapWithLegend() => Column(
    children: [
      Expanded(
        child: FutureBuilder(
          // A new city starts empty, so the old map cannot be tapped.
          key: ValueKey(_selected),
          future: _layout,
          builder: _buildMap,
        ),
      ),
      const SizedBox(height: 8),
      const SeatLegend(),
    ],
  );

  Widget _buildMap(
    BuildContext context,
    AsyncSnapshot<SeatMapLayout> snapshot,
  ) {
    if (snapshot.hasError) {
      return Center(child: Text('Không tải được sơ đồ: ${snapshot.error}'));
    }
    final layout = snapshot.data;
    if (layout == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return SeatMap(layout: layout, view: _view, selection: _selection);
  }
}
