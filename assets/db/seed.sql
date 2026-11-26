-- Mock data. Separate statements with a blank line.

INSERT INTO CITY (Id, Name, Code) VALUES
  (79, 'Hồ Chí Minh', 'HCM'),
  (1,  'Hà Nội',      'HN'),
  (48, 'Đà Nẵng',     'DN');

INSERT INTO TICKET_TYPE (Id, Name, Price, Row, Col) VALUES
  (1, 'Vé VIP',  900000, 5,    10),
  (2, 'Vé ngồi', 750000, 15,   10),
  (3, 'Vé đứng', 650000, NULL, NULL);

-- Seated zones: 50 VIP + 150 seated = 200 seats per city.
-- Grid step is 40. Gap splits each row in two halves: a narrow aisle for VIP,
-- a wide one for seated so its halves sit on both sides of the stage.
WITH RECURSIVE
  num (i) AS (
    SELECT 0
    UNION ALL
    SELECT i + 1 FROM num WHERE i < 15
  ),
  origin (TypeId, X, Y, Gap) AS (
    VALUES (1, 240, 140, 40), (2, 0, 0, 520) -- top-left corner and gap
  )
INSERT INTO SEAT (CityId, TypeId, X, Y, Status)
SELECT
  c.Id,
  t.Id,
  o.X + k.i * 40 + (k.i >= t.Col / 2) * o.Gap,
  o.Y + r.i * 40,
  CASE
    WHEN (r.i * 31 + k.i * 17 + c.Id * 7) % 20 < 5 THEN 'Booked'
    ELSE 'Available'
  END
FROM CITY c
CROSS JOIN TICKET_TYPE t
JOIN origin o ON o.TypeId = t.Id
JOIN num r ON r.i < t.Row
JOIN num k ON k.i < t.Col
ORDER BY c.Id, t.Id, r.i, k.i;

-- Standing zone: 100 tickets per city, 25 already sold.
WITH RECURSIVE
  num (i) AS (
    SELECT 1
    UNION ALL
    SELECT i + 1 FROM num WHERE i < 100
  )
INSERT INTO SEAT (CityId, TypeId, Status)
SELECT c.Id, 3, CASE WHEN n.i % 4 = 0 THEN 'Booked' ELSE 'Available' END
FROM CITY c
CROSS JOIN num n
ORDER BY c.Id, n.i;

-- Seats held by other guests; the triggers set them to 'Locked'.
-- LockedAt 4102444800 (year 2100) keeps these mock locks from expiring.
INSERT INTO SEAT_LOCK (SeatId, CustomerId, LockedAt)
SELECT Id, 'guest-' || Id, 4102444800 FROM SEAT
WHERE Status = 'Available' AND Id % 23 = 0;
