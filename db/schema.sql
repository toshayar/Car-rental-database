-- Run inside database d.kostenko.

-- needed for EXCLUDE with "car_id WITH =" together with a range
CREATE EXTENSION btree_gist;

-- ---------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------

CREATE TABLE branch (
    branch_id bigint GENERATED ALWAYS AS IDENTITY,
    name      text NOT NULL,
    city      text NOT NULL,
    address   text NOT NULL,
    phone     text NOT NULL
);

CREATE TABLE car_model (
    car_model_id bigint GENERATED ALWAYS AS IDENTITY,
    brand        text NOT NULL,
    model_name   text NOT NULL,
    car_class    text NOT NULL,
    seat_count   smallint NOT NULL,
    daily_rate   numeric(12,2) NOT NULL
);

CREATE TABLE extra_option (
    extra_option_id bigint GENERATED ALWAYS AS IDENTITY,
    name            text NOT NULL,
    daily_price     numeric(12,2) NOT NULL
);

CREATE TABLE customer (
    customer_id    bigint GENERATED ALWAYS AS IDENTITY,
    last_name      text NOT NULL,
    first_name     text NOT NULL,
    phone          text NOT NULL,
    email          text NOT NULL,
    license_number text NOT NULL
);

CREATE TABLE car (
    car_id          bigint GENERATED ALWAYS AS IDENTITY,
    car_model_id    bigint NOT NULL,
    home_branch_id  bigint NOT NULL,
    plate_number    text NOT NULL,
    vin             text NOT NULL,
    production_year smallint NOT NULL,
    color           text NOT NULL
);

CREATE TABLE rental (
    rental_id         bigint GENERATED ALWAYS AS IDENTITY,
    customer_id       bigint NOT NULL,
    car_id            bigint NOT NULL,
    pickup_branch_id  bigint NOT NULL,
    return_branch_id  bigint NOT NULL,
    pickup_at         timestamptz NOT NULL,
    planned_return_at timestamptz NOT NULL,
    returned_at       timestamptz,
    daily_rate        numeric(12,2) NOT NULL
);

CREATE TABLE rental_option (
    rental_id       bigint NOT NULL,
    extra_option_id bigint NOT NULL,
    quantity        smallint NOT NULL
);

-- ---------------------------------------------------------------
-- Constraints, grouped by table (parents first)
-- ---------------------------------------------------------------

ALTER TABLE branch
    ADD CONSTRAINT pk_branch PRIMARY KEY (branch_id),
    ADD CONSTRAINT uq_branch_name UNIQUE (name),
    ADD CONSTRAINT uq_branch_city_address UNIQUE (city, address),
    ADD CONSTRAINT uq_branch_phone UNIQUE (phone),
    ADD CONSTRAINT ck_branch_name CHECK (btrim(name) <> ''),
    ADD CONSTRAINT ck_branch_city CHECK (btrim(city) <> ''),
    ADD CONSTRAINT ck_branch_address CHECK (btrim(address) <> ''),
    ADD CONSTRAINT ck_branch_phone CHECK (phone ~ '^\+[0-9]{11,15}$');

ALTER TABLE car_model
    ADD CONSTRAINT pk_car_model PRIMARY KEY (car_model_id),
    ADD CONSTRAINT uq_car_model_brand_model UNIQUE (brand, model_name),
    ADD CONSTRAINT ck_car_model_brand CHECK (btrim(brand) <> ''),
    ADD CONSTRAINT ck_car_model_name CHECK (btrim(model_name) <> ''),
    ADD CONSTRAINT ck_car_model_class
        CHECK (car_class IN ('economy', 'comfort', 'suv', 'minivan', 'premium')),
    ADD CONSTRAINT ck_car_model_seats CHECK (seat_count BETWEEN 2 AND 9),
    ADD CONSTRAINT ck_car_model_rate CHECK (daily_rate > 0);

ALTER TABLE extra_option
    ADD CONSTRAINT pk_extra_option PRIMARY KEY (extra_option_id),
    ADD CONSTRAINT uq_extra_option_name UNIQUE (name),
    ADD CONSTRAINT ck_extra_option_name CHECK (btrim(name) <> ''),
    ADD CONSTRAINT ck_extra_option_price CHECK (daily_price >= 0);

ALTER TABLE customer
    ADD CONSTRAINT pk_customer PRIMARY KEY (customer_id),
    ADD CONSTRAINT uq_customer_phone UNIQUE (phone),
    ADD CONSTRAINT uq_customer_email UNIQUE (email),
    ADD CONSTRAINT uq_customer_license UNIQUE (license_number),
    ADD CONSTRAINT ck_customer_last_name CHECK (btrim(last_name) <> ''),
    ADD CONSTRAINT ck_customer_first_name CHECK (btrim(first_name) <> ''),
    ADD CONSTRAINT ck_customer_phone CHECK (phone ~ '^\+[0-9]{11,15}$'),
    ADD CONSTRAINT ck_customer_email CHECK (email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
    ADD CONSTRAINT ck_customer_license CHECK (license_number ~ '^[0-9]{10}$');

ALTER TABLE car
    ADD CONSTRAINT pk_car PRIMARY KEY (car_id),
    ADD CONSTRAINT uq_car_plate UNIQUE (plate_number),
    ADD CONSTRAINT uq_car_vin UNIQUE (vin),
    ADD CONSTRAINT ck_car_plate CHECK (plate_number ~ '^[A-Z0-9]{6,10}$'),
    ADD CONSTRAINT ck_car_vin CHECK (vin ~ '^[A-HJ-NPR-Z0-9]{17}$'),
    ADD CONSTRAINT ck_car_year CHECK (production_year BETWEEN 2000 AND 2030),
    ADD CONSTRAINT ck_car_color CHECK (btrim(color) <> ''),
    ADD CONSTRAINT fk_car_model FOREIGN KEY (car_model_id)
        REFERENCES car_model (car_model_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ADD CONSTRAINT fk_car_home_branch FOREIGN KEY (home_branch_id)
        REFERENCES branch (branch_id) ON UPDATE CASCADE ON DELETE RESTRICT;

ALTER TABLE rental
    ADD CONSTRAINT pk_rental PRIMARY KEY (rental_id),
    ADD CONSTRAINT ck_rental_planned CHECK (planned_return_at > pickup_at),
    ADD CONSTRAINT ck_rental_returned CHECK (returned_at IS NULL OR returned_at > pickup_at),
    ADD CONSTRAINT ck_rental_rate CHECK (daily_rate > 0),
    ADD CONSTRAINT fk_rental_customer FOREIGN KEY (customer_id)
        REFERENCES customer (customer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ADD CONSTRAINT fk_rental_car FOREIGN KEY (car_id)
        REFERENCES car (car_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ADD CONSTRAINT fk_rental_pickup_branch FOREIGN KEY (pickup_branch_id)
        REFERENCES branch (branch_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ADD CONSTRAINT fk_rental_return_branch FOREIGN KEY (return_branch_id)
        REFERENCES branch (branch_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    -- one car cannot be in two rentals at the same time;
    -- the period ends at the real return, or at the planned return if the car is not back yet;
    -- the end is excluded, so a rental may start at the moment of the previous return
    ADD CONSTRAINT ex_rental_car_no_overlap EXCLUDE USING gist (
        car_id WITH =,
        tstzrange(pickup_at, COALESCE(returned_at, planned_return_at), '[)') WITH &&
    );

ALTER TABLE rental_option
    ADD CONSTRAINT pk_rental_option PRIMARY KEY (rental_id, extra_option_id),
    ADD CONSTRAINT ck_rental_option_quantity CHECK (quantity BETWEEN 1 AND 5),
    ADD CONSTRAINT fk_rental_option_rental FOREIGN KEY (rental_id)
        REFERENCES rental (rental_id) ON UPDATE CASCADE ON DELETE CASCADE,
    ADD CONSTRAINT fk_rental_option_extra FOREIGN KEY (extra_option_id)
        REFERENCES extra_option (extra_option_id) ON UPDATE CASCADE ON DELETE RESTRICT;

-- ---------------------------------------------------------------
-- Indexes on foreign keys (rental.car_id is covered by the EXCLUDE index;
-- rental_option.rental_id is covered by the primary key)
-- ---------------------------------------------------------------

CREATE INDEX ix_car_car_model_id ON car (car_model_id);
CREATE INDEX ix_car_home_branch_id ON car (home_branch_id);
CREATE INDEX ix_rental_customer_id ON rental (customer_id);
CREATE INDEX ix_rental_pickup_branch_id ON rental (pickup_branch_id);
CREATE INDEX ix_rental_return_branch_id ON rental (return_branch_id);
CREATE INDEX ix_rental_option_extra_option_id ON rental_option (extra_option_id);

-- Query-driven indexes for the demonstration queries.
CREATE INDEX ix_car_model_class_rate ON car_model (car_class, daily_rate);
CREATE INDEX ix_rental_unfinished ON rental (pickup_at, rental_id) WHERE returned_at IS NULL;
CREATE INDEX ix_car_production_year ON car (production_year);
