# EventHive Event Booking System

## Project Overview
EventHive is a PostgreSQL database project for a small event booking platform.  
It stores users, events and bookings, and answers practical questions such as which events were never booked, which tech events still have seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- A user is either an attendee or an organizer. Each event belongs to exactly one organizer, and different events can share a title.
- One user can book the same event more than once, and one event can be booked by many users.
- Roles and booking statuses use CHECK constraints.
- A booking keeps its total price as it was on the day of booking. A later change to an event's price does not change old bookings.
- Cancelled bookings stay in the history. They are not deleted, and they are left out of sales and revenue.
- The number of available seats always stays between zero and the total seats.
- Money is stored with two decimal places, and a price of zero is allowed for free events.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.
- Rules that a table cannot enforce are left to the application: a new event starts with all seats available, seats go down on a confirmed booking and come back on a cancellation, an organizer cannot book their own event, and `updated_at` is refreshed on every change (this needs a trigger).

---

## Database Tables

### Users Table
Stores the people who use the platform.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events that organizers create.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because two events can share a title)
- description (required)
- category (required)
- date (required, date and time of the event)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every time a user books tickets for an event. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (1 or more)
- total_price (0 or more, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| Users → Events (organizer) | 1:N | N:1 | A user can organize zero or more events. Each event has exactly one organizer. |
| Users → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Events → Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data such as tickets, price and status. |

---

## ERD
[EventHive Database ERD](https://drawsql.app/teams/tawhidul/diagrams/eventhive)

---

## queries.sql Explanation

All four queries are in the [queries.sql](./queries.sql) file, in order, each with a `-- Query N` comment above it.

---

### Query 1: Booking history
This one needs data from three tables, so I used two INNER JOINs: `bookings` with `users` on `attendee_id`, and `bookings` with `events` on `event_id`. Since `id` exists in all three tables, I wrote `bookings.id` so PostgreSQL knows which one I mean. The columns are renamed with `AS` to `booking_id`, `attendee_name` and `event_title`, and the rows are ordered by booking id. All 15 bookings are shown, including the cancelled ones.

---

### Query 2: Events with no bookings
Here I check each event against `bookings` with `NOT EXISTS`. The subquery has `bookings.event_id = events.id`, so it looks only at the bookings of the event being checked. If it finds none, the event is kept. I did not filter by status, so an event with only a cancelled booking is still treated as booked. The result is events 103 and 105.

---

### Query 3: Available tech events
No join is needed, only a `WHERE` with three conditions joined by `AND`: the date is on or after `2027-02-01 09:00:00+06`, the category is `tech`, and `available_seats >= 1`. I used `>=` so an event starting exactly at 9:00 AM is included. The rows are ordered by event date first, then by id. The result is event 103 followed by 101.

---

### Query 4: Sales and revenue per event
First `WHERE bookings.status = 'confirmed'` removes the cancelled bookings. Then `GROUP BY events.id` makes one row per event, so the two events called "SQL Bootcamp" (101 and 104) stay separate. `COUNT(*)` gives the confirmed bookings, `SUM(tickets_booked)` the tickets sold and `SUM(total_price)` the revenue. `HAVING COUNT(*) > 2` is used because the count only exists after grouping, and `WHERE` cannot filter on it. The rows are ordered by revenue from highest to lowest, and by id when the revenue is equal. The result is events 101, 107 and 104.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Price snapshot stored at booking time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
- Question 1 Answer [Primary keys](https://drive.google.com/file/d/1CuQDdUeRDHJNoLPiRYE5xzSw0inAgR6D/view)
- Question 2 Answer [Foreign keys](https://drive.google.com/file/d/1gWE1j1-zRazEEJ-3KZRHzzYsvKCCe693/view)
- Question 3 Answer [Filtering - WHERE and HAVING](https://drive.google.com/file/d/1tuKfQlDBeFiEmGgWTESkzPSj4a_zdQon/view)
- Question 4 Answer [Joins - INNER JOIN and LEFT JOIN](https://drive.google.com/file/d/18bx2LTH04iVADGuBVRu9dobDpmxlv2A8/view)

---

## Conclusion
EventHive shows how a simple event platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
