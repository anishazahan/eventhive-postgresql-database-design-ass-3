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

## ERD

[View Entity Relationship Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=erd.drawio&dark=auto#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)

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
