import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ticket_booker/data/ticket_database.dart';
import 'package:ticket_booker/models/seat.dart';

// City ids from seed.sql.
const hcm = 79;
const hanoi = 1;
const daNang = 48;

void main() {
  // Lets rootBundle load the .sql assets inside tests.
  TestWidgetsFlutterBinding.ensureInitialized();
  // Runs SQLite on the computer, no device needed.
  sqfliteFfiInit();

  late TicketDatabase db;

  // Every test gets a fresh in-memory database.
  setUp(() async {
    db = await TicketDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  // ---------- Helpers ----------

  /// Inserts a valid VIP seat. [changes] overrides some columns.
  Future<int> insertSeat([Map<String, Object?> changes = const {}]) =>
      db.db.insert('SEAT', {
        'CityId': hcm,
        'TypeId': 1,
        'X': 900,
        'Y': 900,
        ...changes,
      });

  Future<int> lockSeat(Seat seat, String customer) =>
      db.db.insert('SEAT_LOCK', {'SeatId': seat.id, 'CustomerId': customer});

  Future<List<Seat>> availableSeats(int cityId) async =>
      (await db.seats(cityId))
          .where((s) => s.status == SeatStatus.available)
          .toList();

  /// Reads the latest status (also releases expired locks).
  Future<SeatStatus> statusOf(Seat seat) async =>
      (await db.seats(hcm)).firstWhere((s) => s.id == seat.id).status;

  /// Passes only if the database refuses [action].
  Future<void> expectRejected(Future<Object?> action, {String? reason}) =>
      expectLater(action, throwsA(isA<DatabaseException>()), reason: reason);

  // ---------- Tests ----------

  group('seed data', () {
    test('each city has 50 VIP, 150 seated, 100 standing tickets', () async {
      for (final city in [hcm, hanoi, daNang]) {
        final seats = await db.seats(city);
        final standing = seats.where((s) => s.type == TicketType.standing);
        final seated = seats.where((s) => s.type != TicketType.standing);
        final positions = seated.map((s) => (s.x, s.y)).toSet();
        final statuses = seats.map((s) => s.status).toSet();

        expect(standing.length, 100);
        expect(standing.every((s) => s.x == null && s.y == null), isTrue);
        expect(seats.where((s) => s.type == TicketType.vip).length, 50);
        expect(seated.length, 200); // VIP + seated
        expect(positions.length, 200); // no overlapping seats
        expect(statuses, SeatStatus.values.toSet());
      }
    });
  });

  group('constraints', () {
    test('fill the default status', () async {
      final id = await insertSeat();

      final rows = await db.db.query('SEAT', where: 'Id = ?', whereArgs: [id]);

      expect(rows.single['Status'], 'Available');
    });

    test('reject invalid seats', () async {
      final invalidChanges = <Map<String, Object?>>[
        {'CityId': 999}, // unknown city
        {'TypeId': null}, // missing type
        {'Status': 'Sold'}, // unknown status
        {'X': null}, // seated ticket without position
        {'TypeId': 3}, // standing ticket with position
        {'X': 240, 'Y': 140}, // position already taken
      ];

      for (final changes in invalidChanges) {
        await expectRejected(insertSeat(changes), reason: '$changes');
      }
    });

    test('reject statements that break data integrity', () async {
      const statements = [
        'DELETE FROM CITY WHERE Id = 79',
        'DELETE FROM TICKET_TYPE WHERE Id = 1',
        'UPDATE CITY SET Id = 2 WHERE Id = 1',
        'UPDATE TICKET_TYPE SET Price = 0',
        'UPDATE SEAT SET Status = NULL',
        "INSERT INTO SEAT_LOCK (SeatId, CustomerId) VALUES (99999, 'me')",
      ];

      for (final sql in statements) {
        await expectRejected(db.db.execute(sql), reason: sql);
      }
    });
  });

  group('seat lock', () {
    test('marks the seat and blocks other customers', () async {
      final seat = (await availableSeats(hcm)).first;

      await lockSeat(seat, 'me');

      expect(await statusOf(seat), SeatStatus.locked);
      await expectRejected(lockSeat(seat, 'other'));
    });

    test('allows max 5 seats per customer per city', () async {
      final free = await availableSeats(hcm);
      for (final seat in free.take(5)) {
        await lockSeat(seat, 'me');
      }

      await expectRejected(lockSeat(free[5], 'me'));
      // Another city has its own limit.
      await lockSeat((await availableSeats(hanoi)).first, 'me');
    });

    test('expires after 30 minutes but still counts', () async {
      final seat = (await availableSeats(hcm)).first;
      await lockSeat(seat, 'me');

      // Fake time: make the lock 1 minute older than allowed.
      await db.db.rawUpdate(
        'UPDATE SEAT_LOCK SET LockedAt = LockedAt - ? WHERE CustomerId = ?',
        [TicketDatabase.lockDuration.inSeconds + 60, 'me'],
      );
      expect(await statusOf(seat), SeatStatus.available);

      // The old lock still counts, so only four more locks are allowed.
      await lockSeat(seat, 'me');
      final free = await availableSeats(hcm);
      for (final other in free.take(3)) {
        await lockSeat(other, 'me');
      }
      await expectRejected(lockSeat(free[3], 'me'));
    });
  });
}
