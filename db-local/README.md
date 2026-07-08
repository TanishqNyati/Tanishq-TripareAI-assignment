# Local hotel-bookings database (Docker Compose)

PostgreSQL 16 running locally via Docker Compose, with `hotel_bookings`
and `booking_events` created automatically on first startup.

## Start it

```bash
cd db-local
docker compose up -d
```

First run will:
1. Pull `postgres:16-alpine` and `adminer`
2. Create a fresh data volume
3. Automatically execute everything in `init-scripts/` (in filename order):
   - `01_create_tables.sql` - creates both tables, indexes, and the FK/check constraints
   - `02_seed_data.sql` - inserts 4 sample bookings and 6 sample events

Check it's healthy:
```bash
docker compose ps
```

## Connect to it

**psql from your host machine:**
```bash
psql -h localhost -p 5432 -U appadmin -d appdb
# password: localdevpassword (or whatever you set in .env)
```

**psql from inside the container:**
```bash
docker exec -it hotel-bookings-db psql -U appadmin -d appdb
```

**Browser UI (Adminer):** open http://localhost:8080 — system: PostgreSQL,
server: `postgres`, username: `appadmin`, password: `localdevpassword`,
database: `appdb`.

## Verify the schema

```sql
\d hotel_bookings
\d booking_events
```

## Try a query

```sql
SELECT b.hotel_id, b.city, b.status, e.event_type, e.payload
FROM hotel_bookings b
JOIN booking_events e ON e.booking_id = b.id
ORDER BY b.hotel_id, e.created_at;
```

## Schema notes

- `hotel_bookings.id` and defaults use `gen_random_uuid()` (via the
  `pgcrypto` extension) — you can insert without specifying `id` at all.
- `chk_checkout_after_checkin` blocks any row where checkout isn't after
  checkin.
- `chk_amount_non_negative` blocks negative amounts.
- `booking_events.booking_id` has a foreign key to `hotel_bookings.id`
  with `ON DELETE CASCADE` — deleting a booking cleans up its events too.
- A GIN index on `booking_events.payload` makes JSONB containment
  queries (`payload @> '{"source": "web"}'`) fast even as the table grows.
- Indexes are added on the columns most likely to be filtered on
  (`org_id`, `hotel_id`, `status`, `checkin_date`, `event_type`).

## Customize credentials/port

```bash
cp .env.example .env
# edit .env, then:
docker compose up -d
```

## Reset everything (wipe data and re-run init scripts)

```bash
docker compose down -v   # -v removes the data volume too
docker compose up -d
```

## Use MySQL instead

If you'd rather run MySQL, swap the `postgres` service image for
`mysql:8.4`, and adjust `init-scripts/01_create_tables.sql`:
- `UUID` → `CHAR(36)` (MySQL 8 has no native UUID type; generate with
  `UUID()` as a default, or generate UUIDs application-side)
- `JSONB` → `JSON`
- `gen_random_uuid()` → `(UUID())`
- `BIGSERIAL` → `BIGINT AUTO_INCREMENT`
- Mount init scripts to `/docker-entrypoint-initdb.d` (same path MySQL's
  image also uses)
