# EventHive

EventHive is an event management platform database built with PostgreSQL. Organizers can create events and users can book tickets. The database handles seat availability, booking history, and revenue reporting.

## Table Relationships

There are three tables: `users`, `events`, and `bookings`.

**users → events (1:N)**
One user (organizer) can run many events. Each event belongs to exactly one organizer.

**users → bookings (1:N)**
One user (attendee) can make many bookings. Each booking belongs to exactly one user.

**events → bookings (1:N)**
One event can receive many bookings. Each booking is for exactly one event.

**users ↔ events (M:N via bookings)**
A user can attend many events, and an event can have many attendees. This many-to-many relationship is resolved through the `bookings` table.

## Business Rules

- A booking starts as `confirmed` and can be changed to `cancelled`
- Confirmed bookings reduce available seats; cancellations restore them
- Bookings are rejected if there are not enough seats
- An organizer cannot book their own event
- Ticket price at booking time is stored directly — later price changes do not affect existing bookings

## Files

| File | Purpose |
|---|---|
| `schema.sql` | Table definitions, constraints, and triggers |
| `queries.sql` | Four SQL queries for the assignment |

## How to Run

```bash
createdb eventhive
psql -d eventhive -f schema.sql
psql -d eventhive -f queries.sql
```
