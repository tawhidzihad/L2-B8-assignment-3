-- Query 1
SELECT
  bookings.id AS booking_id,
  users.name AS attendee_name,
  bookings.event_id AS event_id,
  events.title AS event_title,
  tickets_booked,
  total_price,
  status
FROM bookings
INNER JOIN users ON bookings.attendee_id = users.id
INNER JOIN events ON bookings.event_id = events.id
ORDER BY bookings.id ASC;

-- Query 2
SELECT
  events.id AS event_id,
  events.title,
  events.category
FROM events
WHERE NOT EXISTS (
  SELECT * FROM bookings WHERE bookings.event_id = events.id
)
ORDER BY events.id ASC;

-- Query 3
SELECT
  events.id AS event_id,
  title,
  available_seats,
  price
FROM events
WHERE date >= '2027-02-01 09:00:00+06'
AND category = 'tech'
AND available_seats >= 1
ORDER BY events.date ASC, events.id ASC;