# 🚆 Railway Management System

A MySQL mini project that manages passengers, trains, stations, schedules, ticket bookings and payments.

**Made by:** Kshiteeja Purekar — TYCO (Division B), Y.B Patil Polytechnic, Akurdi, Pune

## Features
- 6 related tables with primary keys, foreign keys and constraints
- No double booking of a seat (unique train + date + seat)
- Train route with stop order and platform numbers
- `Booking_Summary` view joining passenger, train and station names
- Trigger that confirms a booking automatically when its payment becomes **Paid**
- 8 ready-made queries (joins, `GROUP BY`, aggregate functions, `ORDER BY`)

## Tables
| Table | Purpose |
|---|---|
| Passenger | Passenger details |
| Train | Train number, name and type |
| Station | Station code, name and city |
| Train_Schedule | Stops, timings and platforms for each train |
| Booking | Ticket bookings with seat, class and fare |
| Payment | Payment for each booking |

## Relationships
- Passenger 1 — N Booking
- Train 1 — N Booking
- Train N — N Station (through Train_Schedule)
- Booking 1 — 1 Payment

## How to run
1. Install MySQL 8.0.16 or later and MySQL Workbench.
2. Open `Railway_Management_System.sql` in Workbench.
3. Click **Execute** (the lightning icon) to run the whole script.
4. The `RailwayManagement` database, tables, sample data, view and trigger are created automatically.
5. Scroll to the Queries section to see the results.

## Technologies
MySQL · MySQL Workbench
