-- Tables only. All rules are in constraint.sql.
-- Separate statements with a blank line (the app splits the script on it).

CREATE TABLE CITY (
  Id   INTEGER PRIMARY KEY, -- province code
  Name NVARCHAR(50),
  Code NCHAR(3) -- short name, e.g. 'HN'
);

CREATE TABLE TICKET_TYPE (
  Id    INTEGER PRIMARY KEY, -- 1 = VIP, 2 = seated, 3 = standing
  Name  NVARCHAR(50),
  Price DECIMAL(12, 0), -- VND
  Row   INTEGER, -- rows in the zone, NULL for standing
  Col   INTEGER -- columns in the zone, NULL for standing
);

-- One row per ticket. Standing tickets are the 100 pre-seeded rows per city.
CREATE TABLE SEAT (
  Id     INTEGER PRIMARY KEY, -- ticket id
  CityId INTEGER,
  TypeId INTEGER,
  X      REAL, -- map position, NULL for standing
  Y      REAL,
  Status NVARCHAR(10) -- 'Available', 'Booked', 'Locked'
);

-- Lock history. A lock lasts 30 minutes; old rows are kept to count the limit.
CREATE TABLE SEAT_LOCK (
  Id         INTEGER PRIMARY KEY,
  SeatId     INTEGER,
  CustomerId NVARCHAR(50),
  LockedAt   INTEGER -- unix seconds
);
