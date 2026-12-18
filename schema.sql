-- EventHive · database schema

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS users;

DROP FUNCTION IF EXISTS set_updated_at CASCADE;
DROP FUNCTION IF EXISTS manage_seat_availability CASCADE;
DROP FUNCTION IF EXISTS prevent_organizer_self_booking CASCADE;

-- users table
CREATE TABLE users (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(255) NOT NULL UNIQUE,
    password    TEXT NOT NULL,
    role        VARCHAR(20) NOT NULL DEFAULT 'attendee'
                    CHECK (role IN ('attendee', 'organizer')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- events table
CREATE TABLE events (
    id               INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title            VARCHAR(255) NOT NULL,
    description      TEXT NOT NULL,
    category         VARCHAR(100) NOT NULL,
    date             TIMESTAMPTZ NOT NULL,
    location         VARCHAR(255) NOT NULL,
    total_seats      INTEGER NOT NULL CHECK (total_seats > 0),
    available_seats  INTEGER NOT NULL CHECK (available_seats >= 0),
    price            NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (price >= 0),
    organizer_id     INTEGER NOT NULL REFERENCES users(id),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT available_seats_max CHECK (available_seats <= total_seats)
);

-- bookings table
CREATE TABLE bookings (
    id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id        INTEGER NOT NULL REFERENCES events(id),
    attendee_id     INTEGER NOT NULL REFERENCES users(id),
    tickets_booked  INTEGER NOT NULL CHECK (tickets_booked >= 1),
    total_price     NUMERIC(10, 2) NOT NULL CHECK (total_price >= 0),
    status          VARCHAR(20) NOT NULL DEFAULT 'confirmed'
                        CHECK (status IN ('confirmed', 'cancelled')),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- trigger function: auto-refresh, updated_at on every update
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_events_updated_at
    BEFORE UPDATE ON events
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bookings_updated_at
    BEFORE UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- trigger function: manage available seats on booking insert/update
CREATE OR REPLACE FUNCTION manage_seat_availability()
RETURNS TRIGGER AS $$
BEGIN
    -- new confirmed booking: check seats and decrement
    IF TG_OP = 'INSERT' AND NEW.status = 'confirmed' THEN
        IF (SELECT available_seats FROM events WHERE id = NEW.event_id) < NEW.tickets_booked THEN
            RAISE EXCEPTION 'Not enough seats available for event %', NEW.event_id;
        END IF;
        UPDATE events
            SET available_seats = available_seats - NEW.tickets_booked
            WHERE id = NEW.event_id;

    -- booking cancel and restore seats
    ELSIF TG_OP = 'UPDATE' AND OLD.status = 'confirmed' AND NEW.status = 'cancelled' THEN
        UPDATE events
            SET available_seats = available_seats + OLD.tickets_booked
            WHERE id = NEW.event_id;

    -- booking re-confirmed anddecrement seats again
    ELSIF TG_OP = 'UPDATE' AND OLD.status = 'cancelled' AND NEW.status = 'confirmed' THEN
        IF (SELECT available_seats FROM events WHERE id = NEW.event_id) < NEW.tickets_booked THEN
            RAISE EXCEPTION 'Not enough seats available for event %', NEW.event_id;
        END IF;
        UPDATE events
            SET available_seats = available_seats - NEW.tickets_booked
            WHERE id = NEW.event_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bookings_seat_availability
    AFTER INSERT OR UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION manage_seat_availability();

-- trigger function: prevent organizer from booking their own event
CREATE OR REPLACE FUNCTION prevent_organizer_self_booking()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM events
        WHERE id = NEW.event_id
          AND organizer_id = NEW.attendee_id
    ) THEN
        RAISE EXCEPTION 'Organizer cannot book their own event (event_id: %)', NEW.event_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_organizer_self_booking
    BEFORE INSERT OR UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION prevent_organizer_self_booking();
