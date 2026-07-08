-- Runs automatically on first container start (empty data volume only).
-- Enables gen_random_uuid() for UUID primary keys.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------------------------------------------------------------------------
-- hotel_bookings
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS hotel_bookings (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id         UUID NOT NULL,
    hotel_id       VARCHAR(100) NOT NULL,
    city           VARCHAR(100) NOT NULL,
    checkin_date   DATE NOT NULL,
    checkout_date  DATE NOT NULL,
    amount         NUMERIC(12,2) NOT NULL,
    status         VARCHAR(50) NOT NULL,
    created_at     TIMESTAMP NOT NULL DEFAULT now(),

    CONSTRAINT chk_checkout_after_checkin CHECK (checkout_date > checkin_date),
    CONSTRAINT chk_amount_non_negative CHECK (amount >= 0)
);

-- Common access patterns: filter by org, by hotel, by status, by date range
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_org_id       ON hotel_bookings (org_id);
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_hotel_id     ON hotel_bookings (hotel_id);
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_status       ON hotel_bookings (status);
CREATE INDEX IF NOT EXISTS idx_hotel_bookings_checkin_date ON hotel_bookings (checkin_date);

-- ---------------------------------------------------------------------------
-- booking_events
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS booking_events (
    id          BIGSERIAL PRIMARY KEY,
    booking_id  UUID NOT NULL,
    event_type  VARCHAR(100) NOT NULL,
    payload     JSONB,
    created_at  TIMESTAMP NOT NULL DEFAULT now(),

    CONSTRAINT fk_booking_events_booking
        FOREIGN KEY (booking_id) REFERENCES hotel_bookings (id)
        ON DELETE CASCADE
);

-- Lookups by booking, by event type, and JSONB payload queries
CREATE INDEX IF NOT EXISTS idx_booking_events_booking_id  ON booking_events (booking_id);
CREATE INDEX IF NOT EXISTS idx_booking_events_event_type  ON booking_events (event_type);
CREATE INDEX IF NOT EXISTS idx_booking_events_payload_gin ON booking_events USING GIN (payload);
