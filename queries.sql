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