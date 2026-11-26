import 'package:material_ui/material_ui.dart';

import 'data/ticket_database.dart';
import 'ui/seat_map_screen.dart';
import 'ui/app_theme.dart';

Future<void> main() async {
  // Required to use plugins and assets before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final database = await TicketDatabase.open();
  runApp(TicketBookerApp(database: database));
}

class TicketBookerApp extends StatelessWidget {
  const TicketBookerApp({super.key, required this.database});

  final TicketDatabase database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ticket Booker',
      theme: AppTheme.dark,
      home: SeatMapScreen(database: database),
    );
  }
}
