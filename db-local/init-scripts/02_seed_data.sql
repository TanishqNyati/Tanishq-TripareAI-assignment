-- Sample data for local testing. Safe to delete this file if you'd
-- rather start with empty tables.

INSERT INTO hotel_bookings (id, org_id, hotel_id, city, checkin_date, checkout_date, amount, status, created_at)
VALUES
    ('11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'HTL-DEL-001', 'Delhi',    '2026-08-10', '2026-08-12', 8500.00,  'confirmed', now()),
    ('22222222-2222-2222-2222-222222222222', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'HTL-BOM-014', 'Mumbai',   '2026-08-15', '2026-08-18', 15200.50, 'confirmed', now()),
    ('33333333-3333-3333-3333-333333333333', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'HTL-BLR-007', 'Bengaluru','2026-09-01', '2026-09-03', 6300.00,  'cancelled', now()),
    ('44444444-4444-4444-4444-444444444444', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'HTL-GOA-002', 'Goa',      '2026-12-24', '2026-12-27', 22750.00, 'pending',   now())
ON CONFLICT (id) DO NOTHING;

INSERT INTO booking_events (booking_id, event_type, payload, created_at)
VALUES
    ('11111111-1111-1111-1111-111111111111', 'booking_created',  '{"source": "web", "channel": "direct"}',           now()),
    ('11111111-1111-1111-1111-111111111111', 'payment_captured', '{"amount": 8500.00, "method": "card"}',            now()),
    ('22222222-2222-2222-2222-222222222222', 'booking_created',  '{"source": "app", "channel": "partner"}',          now()),
    ('33333333-3333-3333-3333-333333333333', 'booking_created',  '{"source": "web", "channel": "direct"}',           now()),
    ('33333333-3333-3333-3333-333333333333', 'booking_cancelled','{"reason": "customer_request", "refund": true}',   now()),
    ('44444444-4444-4444-4444-444444444444', 'booking_created',  '{"source": "web", "channel": "direct"}',           now());
