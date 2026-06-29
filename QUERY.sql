-- =========================================================================
-- SYSTEM: Football Ticket Booking System Database Setup Template
-- DESCRIPTION: Pseudo-DDL Template for Table Creation & Data Insertion
-- INSTRUCTIONS: Replace 'TYPE' and the constraint placeholders with your own
--               actual data types, relational keys, and check criteria.
-- =========================================================================

-- DROP TABLES IF THEY ALREADY EXIST TO PREVENT CONFLICTS
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Matches;
DROP TABLE IF EXISTS Users;

-- =========================================================================
-- 1. CREATE USERS TABLE
-- =========================================================================
create table Users (
  user_id int not null,
  full_name varchar(50) not null,
  email varchar(50) not null,
  role varchar(20) not null,
  phone_number varchar(20),

  -- constraint to make 'user_id' the Primary Key
  constraint users_pk primary key (user_id),

  --constraint to ensure 'email' values are never duplicated
    constraint users_uq_email unique(email),
  --constraint to restrict 'role' to specific allowed strings
    constraint chk_users_role check (role in ('Ticket Manager', 'Football Fan'))
);

-- =========================================================================
-- 2. CREATE MATCHES TABLE
-- =========================================================================
create table Matches (
  match_id int not null,
  fixture varchar(100) not null,
  tournament_category varchar(50) not null,
  base_ticket_price int not null,
  match_status varchar(20) not null,

  --constraint to make 'match_id' the Primary Key
  constraint matches_pk primary key (match_id),
  -- Write your check constraint to prevent negative ticket prices
  constraint matches_price_chk check(base_ticket_price >= 0),
  -- Write your check constraint to restrict 'match_status' values
  constraint matches_status_chk check(match_status in ('Available', 'Selling Fast', 'Sold Out', 'Postponed'))
);

-- =========================================================================
-- 3. CREATE BOOKINGS TABLE
-- =========================================================================
create table Bookings(
  booking_id int not null,
  user_id int,
  match_id int,
  seat_number varchar(20),
  payment_status varchar(20),
    total_cost int not null,

    --constraint to make 'booking_id' the Primary Key
    constraint bookings_pk primary key (booking_id),
  
    --Foreign Key constraint linking 'user_id' to the Users table
    constraint bookings_user_fk foreign key (user_id) references Users(user_id) on delete set null on update cascade,
  
    --Foreign Key constraint linking 'match_id' to the Matches table
    constraint bookings_match_fk foreign key (match_id) references Matches(match_id) on delete set null on update cascade,
  
    --constraint to ensure 'total_cost' is non-negative
    constraint bookings_cost_chk check(total_cost>=0),
  
    --constraint to restrict 'payment_status' values
    constraint bookings_payment_chk check(payment_status in ('Pending', 'Confirmed', 'Cancelled', 'Refunded'))
);


-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO USERS
-- =========================================================================
INSERT INTO Users (user_id, full_name, email, role, phone_number) VALUES
(1, 'Tanvir Rahman', 'tanvir@mail.com', 'Football Fan', '+8801711111111'),
(2, 'Asif Haque', 'asif@mail.com', 'Football Fan', '+8801722222222'),
(3, 'Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
(4, 'Jannat Ara', 'jannat@mail.com', 'Football Fan', NULL);

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO MATCHES
-- =========================================================================
INSERT INTO Matches (match_id, fixture, tournament_category, base_ticket_price, match_status) VALUES
(101, 'Real Madrid vs Barcelona', 'Champions League', 150.00, 'Available'),
(102, 'Man City vs Liverpool', 'Premier League', 120.00, 'Selling Fast'),
(103, 'Bayern Munich vs PSG', 'Champions League', 130.00, 'Available'),
(104, 'AC Milan vs Inter Milan', 'Serie A', 90.00, 'Sold Out'),
(105, 'Juventus vs Roma', 'Serie A', 80.00, 'Available');

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO BOOKINGS
-- =========================================================================
INSERT INTO Bookings (booking_id, user_id, match_id, seat_number, payment_status, total_cost) VALUES
(501, 1, 101, 'A-12', 'Confirmed', 150.00),
(502, 1, 102, 'B-04', 'Confirmed', 120.00),
(503, 2, 101, 'A-13', 'Confirmed', 150.00),
(504, 2, 101, NULL, NULL, 150.00),
(505, 3, 102, 'C-20', 'Pending', 120.00);


--Query 1: Retrieve all upcoming football matches belonging to the 'Champions League' where the match status is 'Available'.
select match_id, fixture, base_ticket_price from Matches where tournament_category = 'Champions League' and match_status = 'Available';

--Query 2: Search for all users whose full names start with 'Tanvir' or contain the phrase 'Haque' (case-insensitive).
select user_id, full_name, email from Users where full_name ilike 'Tanvir%' or full_name ilike '%Haque%';

--Query 3: Retrieve all booking records where the payment status is missing (NULL), replacing the empty result with 'Action Required'.
select booking_id, user_id, match_id, coalesce(payment_status, 'Action Required') as systematic_status from Bookings where payment_status is null

--Query 4: Retrieve match booking details along with the User's full name and the scheduled Match fixture teams.
select b.booking_id, u.full_name, m.fixture, b.total_cost from Bookings b inner join Users u on b.user_id = u.user_id 
inner join Matches m on b.match_id = m.match_id;

--Query 5: Display a comprehensive list of all users and their booking IDs, ensuring that fans who have never bought a ticket are still listed.
select u.user_id, u.full_name, b.booking_id from Users u left join Bookings b on u.user_id = b.user_id order by u.user_id, b.booking_id;

--Query 6: Find all ticket bookings where the total cost is strictly higher than the average cost of all ticket bookings.
select booking_id, match_id, total_cost from Bookings where total_cost > (select avg(total_cost) from Bookings)

--Query 7: Retrieve the top 2 most expensive matches sorted by base ticket price, skipping the absolute highest premium match.
select match_id, fixture, base_ticket_price from Matches order by base_ticket_price desc limit 2 offset 1;