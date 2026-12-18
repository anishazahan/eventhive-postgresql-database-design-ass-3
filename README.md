# EventHive — Database Design & SQL Queries

## Overview

EventHive is an event management platform database. It allows organizers to create events and attendees to book tickets for those events.

## Database

- **Database name:** eventhive
- **PostgreSQL version:** 16

## Table Relationships

- A **User** can organize zero or more **Events** (1:N)
- A **User** can make zero or more **Bookings** (1:N)
- An **Event** can have zero or more **Bookings** (1:N)
- A **User** attends many **Events** through **Bookings** (M:N via bookings)

## Files

| File              | Purpose                                      |
| ----------------- | -------------------------------------------- |
| `schema.sql`      | Table definitions, constraints, and triggers |
| `queries.sql`     | Four SQL queries for the assignment          |
| `sample_data.sql` | Sample data for local testing only           |

## How to Run

```bash
# Create database
createdb eventhive

# Apply schema
psql -d eventhive -f schema.sql

# Load sample data (for testing only)
psql -d eventhive -f sample_data.sql

# Run queries
psql -d eventhive -f queries.sql
```
