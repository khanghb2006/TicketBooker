import 'package:material_ui/material_ui.dart';

import '../data/ticket_database.dart';
import 'seat_map_layout.dart';
import 'seat_map_painter.dart';
import 'seat_legend.dart';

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
    (id: 79, name: 'Hồ Chí Minh'),
    (id: 1, name: 'Hà Nội'),
    (id: 48, name: 'Đà Nẵng'),
  ];

  var _selected = 0;

  // Kept in state so rebuilding the UI does not query the database again.
  late Future<SeatMapLayout> _layout = _loadLayout();

  Future<SeatMapLayout> _loadLayout() async =>
      SeatMapLayout(await widget.database.seats(_cities[_selected].id));

  void _selectCity(int index) {
    setState(() {
      _selected = index;
      _layout = _loadLayout();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_cities[_selected].name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: FutureBuilder(future: _layout, builder: _buildMap),
              ),
              const SizedBox(height: 12),
              const SeatLegend(),
            ],
          ),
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
    return CustomPaint(size: Size.infinite, painter: SeatMapPainter(layout));
  }
}
