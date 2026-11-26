import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../models/seat.dart';

class TicketDatabase {
  TicketDatabase._(this.db);

  final Database db;

  static const lockDuration = Duration(minutes: 30);

  /// [factory] and [path] are only needed for desktop tests.
  static Future<TicketDatabase> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final db = await dbFactory.openDatabase(
      path ?? '${await dbFactory.getDatabasesPath()}/ticket_booker.db',
      options: OpenDatabaseOptions(
        // After editing the .sql files, uninstall the app (or add onUpgrade).
        version: 1,
        onCreate: (db, _) async {
          await _runScript(db, 'assets/db/schema.sql');
          await _runScript(db, 'assets/db/constraint.sql');
          await _runScript(db, 'assets/db/seed.sql');
        },
      ),
    );
    return TicketDatabase._(db);
  }

  // ponytail: statements are split on ';' + blank line, so no blank lines
  // inside a trigger.
  static Future<void> _runScript(Database db, String asset) async {
    final sql = (await rootBundle.loadString(asset)).replaceAll(
      RegExp(r'--.*'),
      '',
    );
    for (final statement in sql.split(RegExp(r';[ \t]*\r?\n[ \t]*\r?\n'))) {
      if (statement.trim().isNotEmpty) await db.execute(statement);
    }
  }

  /// Frees seats whose lock is older than [lockDuration].
  Future<void> releaseExpiredLocks() => db.rawUpdate(
    '''
    UPDATE SEAT SET Status = 'Available'
    WHERE Status = 'Locked' AND NOT EXISTS (
      SELECT 1 FROM SEAT_LOCK l
      WHERE l.SeatId = SEAT.Id
        AND l.LockedAt > CAST(strftime('%s', 'now') AS INTEGER) - ?
    )
    ''',
    [lockDuration.inSeconds],
  );

  Future<List<Seat>> seats(int cityId) async {
    await releaseExpiredLocks();
    final rows = await db.rawQuery(
      '''
      SELECT s.Id, s.TypeId, t.Price, s.X, s.Y, s.Status
      FROM SEAT s
      JOIN TICKET_TYPE t ON t.Id = s.TypeId
      WHERE s.CityId = ?
      ORDER BY s.Id
      ''',
      [cityId],
    );
    return rows.map(Seat.fromRow).toList();
  }

  Future<void> close() => db.close();
}
