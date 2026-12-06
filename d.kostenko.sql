--
-- PostgreSQL database dump
--

\restrict 3p5Xj7WYyHbKClYt2EDuLtjV9ZmmobhQ1hUQ3mQbxcayU2leI6UeDmthgwyuD5Z

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "d.kostenko";
--
-- Name: d.kostenko; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "d.kostenko" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.utf8';


\unrestrict 3p5Xj7WYyHbKClYt2EDuLtjV9ZmmobhQ1hUQ3mQbxcayU2leI6UeDmthgwyuD5Z
\connect "d.kostenko"
\restrict 3p5Xj7WYyHbKClYt2EDuLtjV9ZmmobhQ1hUQ3mQbxcayU2leI6UeDmthgwyuD5Z

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: branch; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branch (
    branch_id bigint NOT NULL,
    name text NOT NULL,
    city text NOT NULL,
    address text NOT NULL,
    phone text NOT NULL,
    CONSTRAINT ck_branch_address CHECK ((btrim(address) <> ''::text)),
    CONSTRAINT ck_branch_city CHECK ((btrim(city) <> ''::text)),
    CONSTRAINT ck_branch_name CHECK ((btrim(name) <> ''::text)),
    CONSTRAINT ck_branch_phone CHECK ((phone ~ '^\+[0-9]{11,15}$'::text))
);


--
-- Name: branch_branch_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.branch ALTER COLUMN branch_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.branch_branch_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: car; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.car (
    car_id bigint NOT NULL,
    car_model_id bigint NOT NULL,
    home_branch_id bigint NOT NULL,
    plate_number text NOT NULL,
    vin text NOT NULL,
    production_year smallint NOT NULL,
    color text NOT NULL,
    CONSTRAINT ck_car_color CHECK ((btrim(color) <> ''::text)),
    CONSTRAINT ck_car_plate CHECK ((plate_number ~ '^[A-Z0-9]{6,10}$'::text)),
    CONSTRAINT ck_car_vin CHECK ((vin ~ '^[A-HJ-NPR-Z0-9]{17}$'::text)),
    CONSTRAINT ck_car_year CHECK (((production_year >= 2000) AND (production_year <= 2030)))
);


--
-- Name: car_car_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.car ALTER COLUMN car_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.car_car_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: car_model; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.car_model (
    car_model_id bigint NOT NULL,
    brand text NOT NULL,
    model_name text NOT NULL,
    car_class text NOT NULL,
    seat_count smallint NOT NULL,
    daily_rate numeric(12,2) NOT NULL,
    CONSTRAINT ck_car_model_brand CHECK ((btrim(brand) <> ''::text)),
    CONSTRAINT ck_car_model_class CHECK ((car_class = ANY (ARRAY['economy'::text, 'comfort'::text, 'suv'::text, 'minivan'::text, 'premium'::text]))),
    CONSTRAINT ck_car_model_name CHECK ((btrim(model_name) <> ''::text)),
    CONSTRAINT ck_car_model_rate CHECK ((daily_rate > (0)::numeric)),
    CONSTRAINT ck_car_model_seats CHECK (((seat_count >= 2) AND (seat_count <= 9)))
);


--
-- Name: car_model_car_model_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.car_model ALTER COLUMN car_model_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.car_model_car_model_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: customer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer (
    customer_id bigint NOT NULL,
    last_name text NOT NULL,
    first_name text NOT NULL,
    phone text NOT NULL,
    email text NOT NULL,
    license_number text NOT NULL,
    CONSTRAINT ck_customer_email CHECK ((email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'::text)),
    CONSTRAINT ck_customer_first_name CHECK ((btrim(first_name) <> ''::text)),
    CONSTRAINT ck_customer_last_name CHECK ((btrim(last_name) <> ''::text)),
    CONSTRAINT ck_customer_license CHECK ((license_number ~ '^[0-9]{10}$'::text)),
    CONSTRAINT ck_customer_phone CHECK ((phone ~ '^\+[0-9]{11,15}$'::text))
);


--
-- Name: customer_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.customer ALTER COLUMN customer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.customer_customer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: extra_option; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.extra_option (
    extra_option_id bigint NOT NULL,
    name text NOT NULL,
    daily_price numeric(12,2) NOT NULL,
    CONSTRAINT ck_extra_option_name CHECK ((btrim(name) <> ''::text)),
    CONSTRAINT ck_extra_option_price CHECK ((daily_price >= (0)::numeric))
);


--
-- Name: extra_option_extra_option_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.extra_option ALTER COLUMN extra_option_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.extra_option_extra_option_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: rental; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rental (
    rental_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    car_id bigint NOT NULL,
    pickup_branch_id bigint NOT NULL,
    return_branch_id bigint NOT NULL,
    pickup_at timestamp with time zone NOT NULL,
    planned_return_at timestamp with time zone NOT NULL,
    returned_at timestamp with time zone,
    daily_rate numeric(12,2) NOT NULL,
    CONSTRAINT ck_rental_planned CHECK ((planned_return_at > pickup_at)),
    CONSTRAINT ck_rental_rate CHECK ((daily_rate > (0)::numeric)),
    CONSTRAINT ck_rental_returned CHECK (((returned_at IS NULL) OR (returned_at > pickup_at)))
);


--
-- Name: rental_option; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rental_option (
    rental_id bigint NOT NULL,
    extra_option_id bigint NOT NULL,
    quantity smallint NOT NULL,
    CONSTRAINT ck_rental_option_quantity CHECK (((quantity >= 1) AND (quantity <= 5)))
);


--
-- Name: rental_rental_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.rental ALTER COLUMN rental_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.rental_rental_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: branch; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.branch (branch_id, name, city, address, phone) FROM stdin;
1	Nevsky Center	Saint Petersburg	Nevsky Prospekt 24	+78125550101
2	Pulkovo Airport	Saint Petersburg	Pulkovskoe Shosse 41	+78125550102
3	Vasilievsky Island	Saint Petersburg	6th Line 31	+78125550103
4	Moscow Central	Moscow	Tverskaya Street 12	+74955550104
5	Sheremetyevo Airport	Moscow	Sheremetyevo Highway 5	+74955550105
6	Kazan Center	Kazan	Baumana Street 19	+78435550106
7	Sochi Resort	Sochi	Kurortny Prospekt 50	+78625550107
8	Kaliningrad Port	Kaliningrad	Leninsky Prospekt 14	+74015550108
9	Novosibirsk Center	Novosibirsk	Krasny Prospekt 35	+73835550109
10	Yekaterinburg Center	Yekaterinburg	Lenina Street 8	+73435550110
\.


--
-- Data for Name: car; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.car (car_id, car_model_id, home_branch_id, plate_number, vin, production_year, color) FROM stdin;
1	1	1	A101AA78	XW8ZZZ61ZNG000001	2022	white
2	1	2	B202BB78	XW8ZZZ61ZNG000002	2023	black
3	2	1	C303CC78	XW8ZZZ61ZNG000003	2021	silver
4	2	4	E404EE78	XW8ZZZ61ZNG000004	2022	blue
5	3	1	H505HH78	XW8ZZZ61ZNG000005	2023	gray
6	3	4	K606KK78	XW8ZZZ61ZNG000006	2024	white
7	4	2	M707MM78	XW8ZZZ61ZNG000007	2022	black
8	4	6	O808OO78	XW8ZZZ61ZNG000008	2023	silver
9	5	3	P909PP78	XW8ZZZ61ZNG000009	2024	white
10	5	5	T110TT77	XW8ZZZ61ZNG000010	2022	gray
11	6	7	X211XX77	XW8ZZZ61ZNG000011	2023	green
12	6	1	Y312YY77	XW8ZZZ61ZNG000012	2024	blue
13	7	4	A413AB77	XW8ZZZ61ZNG000013	2025	black
14	8	2	B514BC77	XW8ZZZ61ZNG000014	2025	white
15	9	7	C615CE16	XW8ZZZ61ZNG000015	2023	silver
16	10	8	E716EH23	XW8ZZZ61ZNG000016	2022	red
17	10	6	H817HK39	XW8ZZZ61ZNG000017	2021	gray
18	3	5	K918KM78	XW8ZZZ61ZNG000018	2025	blue
\.


--
-- Data for Name: car_model; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.car_model (car_model_id, brand, model_name, car_class, seat_count, daily_rate) FROM stdin;
1	Kia	Rio	economy	5	2200.00
2	Hyundai	Solaris	economy	5	2300.00
3	Skoda	Octavia	comfort	5	3200.00
4	Toyota	Camry	comfort	5	4200.00
5	Volkswagen	Tiguan	suv	5	4800.00
6	Toyota	RAV4	suv	5	5200.00
7	Mercedes-Benz	E-Class	premium	5	9500.00
8	BMW	5 Series	premium	5	9800.00
9	Volkswagen	Caravelle	minivan	9	6500.00
10	Renault	Duster	suv	5	3600.00
\.


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.customer (customer_id, last_name, first_name, phone, email, license_number) FROM stdin;
1	Ivanov	Ivan	+79115550001	ivan.ivanov@example.com	7800000001
2	Petrova	Anna	+79115550002	anna.petrova@example.com	7800000002
3	Sidorov	Pavel	+79115550003	pavel.sidorov@example.com	7800000003
4	Smirnova	Olga	+79115550004	olga.smirnova@example.com	7800000004
5	Kuznetsov	Dmitry	+79115550005	dmitry.kuznetsov@example.com	7800000005
6	Popova	Elena	+79115550006	elena.popova@example.com	7800000006
7	Volkov	Sergey	+79115550007	sergey.volkov@example.com	7800000007
8	Sokolova	Maria	+79115550008	maria.sokolova@example.com	7800000008
9	Lebedev	Andrey	+79115550009	andrey.lebedev@example.com	7800000009
10	Kozlova	Natalia	+79115550010	natalia.kozlova@example.com	7800000010
11	Novikov	Alexey	+79115550011	alexey.novikov@example.com	7800000011
12	Morozova	Irina	+79115550012	irina.morozova@example.com	7800000012
\.


--
-- Data for Name: extra_option; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.extra_option (extra_option_id, name, daily_price) FROM stdin;
1	Child seat	300.00
2	GPS navigator	250.00
3	Winter tires	400.00
4	Additional driver	500.00
5	Roof box	350.00
6	Wi-Fi router	200.00
7	Snow chains	150.00
8	Bike rack	300.00
9	Dash camera	180.00
10	Full insurance	800.00
\.


--
-- Data for Name: rental; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rental (rental_id, customer_id, car_id, pickup_branch_id, return_branch_id, pickup_at, planned_return_at, returned_at, daily_rate) FROM stdin;
1	1	1	1	1	2026-01-10 07:00:00+00	2026-01-13 07:00:00+00	2026-01-13 06:30:00+00	2200.00
2	2	3	1	1	2026-01-15 09:00:00+00	2026-01-20 09:00:00+00	2026-01-20 08:00:00+00	2300.00
3	3	5	1	1	2026-02-02 06:00:00+00	2026-02-06 06:00:00+00	2026-02-06 07:00:00+00	3200.00
4	4	7	2	2	2026-02-10 11:00:00+00	2026-02-17 11:00:00+00	2026-02-17 10:00:00+00	4200.00
5	1	9	3	3	2026-03-01 07:00:00+00	2026-03-05 07:00:00+00	2026-03-05 07:00:00+00	4800.00
6	5	2	2	2	2026-03-12 08:00:00+00	2026-03-15 08:00:00+00	2026-03-15 09:00:00+00	2200.00
7	6	4	4	6	2026-03-20 07:00:00+00	2026-03-23 07:00:00+00	2026-03-23 06:00:00+00	2300.00
8	2	13	4	4	2026-04-02 07:00:00+00	2026-04-05 07:00:00+00	2026-04-05 08:00:00+00	9500.00
9	7	10	5	5	2026-04-10 07:00:00+00	2026-04-17 07:00:00+00	2026-04-17 07:00:00+00	4800.00
10	3	11	7	7	2026-05-01 07:00:00+00	2026-05-08 07:00:00+00	2026-05-08 06:00:00+00	5200.00
11	8	15	7	2	2026-05-15 07:00:00+00	2026-05-20 07:00:00+00	2026-05-20 09:00:00+00	6500.00
12	9	14	2	1	2026-06-03 07:00:00+00	2026-06-06 07:00:00+00	2026-06-06 07:00:00+00	9800.00
13	4	12	1	4	2026-06-10 07:00:00+00	2026-06-14 07:00:00+00	2026-06-14 08:00:00+00	5200.00
14	10	8	6	6	2026-06-20 07:00:00+00	2026-06-25 07:00:00+00	2026-06-25 07:00:00+00	4200.00
15	5	16	8	8	2026-07-01 07:00:00+00	2026-07-08 07:00:00+00	2026-07-08 06:00:00+00	3600.00
16	6	6	4	1	2026-07-10 07:00:00+00	2026-07-14 07:00:00+00	2026-07-14 07:00:00+00	3200.00
17	1	1	1	9	2026-08-02 07:00:00+00	2026-08-06 07:00:00+00	2026-08-06 06:00:00+00	2100.00
18	7	3	1	1	2026-08-15 07:00:00+00	2026-08-18 07:00:00+00	2026-08-18 07:00:00+00	2300.00
19	9	9	3	3	2026-09-05 07:00:00+00	2026-09-12 07:00:00+00	2026-09-12 06:00:00+00	4800.00
20	11	7	2	10	2026-09-20 07:00:00+00	2026-09-25 07:00:00+00	2026-09-25 11:00:00+00	4200.00
21	8	9	3	3	2026-10-05 07:00:00+00	2026-10-09 07:00:00+00	2026-10-09 07:00:00+00	4800.00
22	3	2	2	2	2026-11-28 07:00:00+00	2026-12-05 07:00:00+00	\N	2200.00
23	10	10	5	5	2026-11-20 07:00:00+00	2026-11-27 07:00:00+00	\N	4800.00
24	2	2	2	2	2026-12-10 07:00:00+00	2026-12-14 07:00:00+00	\N	2200.00
\.


--
-- Data for Name: rental_option; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.rental_option (rental_id, extra_option_id, quantity) FROM stdin;
1	1	1
1	2	1
2	2	1
3	1	1
3	10	1
4	4	1
4	10	1
5	5	1
8	10	1
9	8	1
10	2	1
10	8	2
11	1	5
11	6	1
13	2	1
14	9	1
17	10	1
22	3	1
\.


--
-- Name: branch_branch_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.branch_branch_id_seq', 10, true);


--
-- Name: car_car_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.car_car_id_seq', 18, true);


--
-- Name: car_model_car_model_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.car_model_car_model_id_seq', 10, true);


--
-- Name: customer_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_customer_id_seq', 12, true);


--
-- Name: extra_option_extra_option_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.extra_option_extra_option_id_seq', 10, true);


--
-- Name: rental_rental_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rental_rental_id_seq', 24, true);


--
-- Name: rental ex_rental_car_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental
    ADD CONSTRAINT ex_rental_car_no_overlap EXCLUDE USING gist (car_id WITH =, tstzrange(pickup_at, COALESCE(returned_at, planned_return_at), '[)'::text) WITH &&);


--
-- Name: branch pk_branch; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch
    ADD CONSTRAINT pk_branch PRIMARY KEY (branch_id);


--
-- Name: car pk_car; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car
    ADD CONSTRAINT pk_car PRIMARY KEY (car_id);


--
-- Name: car_model pk_car_model; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car_model
    ADD CONSTRAINT pk_car_model PRIMARY KEY (car_model_id);


--
-- Name: customer pk_customer; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT pk_customer PRIMARY KEY (customer_id);


--
-- Name: extra_option pk_extra_option; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.extra_option
    ADD CONSTRAINT pk_extra_option PRIMARY KEY (extra_option_id);


--
-- Name: rental pk_rental; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental
    ADD CONSTRAINT pk_rental PRIMARY KEY (rental_id);


--
-- Name: rental_option pk_rental_option; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental_option
    ADD CONSTRAINT pk_rental_option PRIMARY KEY (rental_id, extra_option_id);


--
-- Name: branch uq_branch_city_address; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch
    ADD CONSTRAINT uq_branch_city_address UNIQUE (city, address);


--
-- Name: branch uq_branch_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch
    ADD CONSTRAINT uq_branch_name UNIQUE (name);


--
-- Name: branch uq_branch_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branch
    ADD CONSTRAINT uq_branch_phone UNIQUE (phone);


--
-- Name: car_model uq_car_model_brand_model; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car_model
    ADD CONSTRAINT uq_car_model_brand_model UNIQUE (brand, model_name);


--
-- Name: car uq_car_plate; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car
    ADD CONSTRAINT uq_car_plate UNIQUE (plate_number);


--
-- Name: car uq_car_vin; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car
    ADD CONSTRAINT uq_car_vin UNIQUE (vin);


--
-- Name: customer uq_customer_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT uq_customer_email UNIQUE (email);


--
-- Name: customer uq_customer_license; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT uq_customer_license UNIQUE (license_number);


--
-- Name: customer uq_customer_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT uq_customer_phone UNIQUE (phone);


--
-- Name: extra_option uq_extra_option_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.extra_option
    ADD CONSTRAINT uq_extra_option_name UNIQUE (name);


--
-- Name: ix_car_car_model_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_car_car_model_id ON public.car USING btree (car_model_id);


--
-- Name: ix_car_home_branch_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_car_home_branch_id ON public.car USING btree (home_branch_id);


--
-- Name: ix_car_model_class_rate; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_car_model_class_rate ON public.car_model USING btree (car_class, daily_rate);


--
-- Name: ix_car_production_year; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_car_production_year ON public.car USING btree (production_year);


--
-- Name: ix_rental_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rental_customer_id ON public.rental USING btree (customer_id);


--
-- Name: ix_rental_option_extra_option_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rental_option_extra_option_id ON public.rental_option USING btree (extra_option_id);


--
-- Name: ix_rental_pickup_branch_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rental_pickup_branch_id ON public.rental USING btree (pickup_branch_id);


--
-- Name: ix_rental_return_branch_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rental_return_branch_id ON public.rental USING btree (return_branch_id);


--
-- Name: ix_rental_unfinished; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_rental_unfinished ON public.rental USING btree (pickup_at, rental_id) WHERE (returned_at IS NULL);


--
-- Name: car fk_car_home_branch; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car
    ADD CONSTRAINT fk_car_home_branch FOREIGN KEY (home_branch_id) REFERENCES public.branch(branch_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: car fk_car_model; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.car
    ADD CONSTRAINT fk_car_model FOREIGN KEY (car_model_id) REFERENCES public.car_model(car_model_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rental fk_rental_car; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental
    ADD CONSTRAINT fk_rental_car FOREIGN KEY (car_id) REFERENCES public.car(car_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rental fk_rental_customer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental
    ADD CONSTRAINT fk_rental_customer FOREIGN KEY (customer_id) REFERENCES public.customer(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rental_option fk_rental_option_extra; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental_option
    ADD CONSTRAINT fk_rental_option_extra FOREIGN KEY (extra_option_id) REFERENCES public.extra_option(extra_option_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rental_option fk_rental_option_rental; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental_option
    ADD CONSTRAINT fk_rental_option_rental FOREIGN KEY (rental_id) REFERENCES public.rental(rental_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: rental fk_rental_pickup_branch; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental
    ADD CONSTRAINT fk_rental_pickup_branch FOREIGN KEY (pickup_branch_id) REFERENCES public.branch(branch_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: rental fk_rental_return_branch; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rental
    ADD CONSTRAINT fk_rental_return_branch FOREIGN KEY (return_branch_id) REFERENCES public.branch(branch_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict 3p5Xj7WYyHbKClYt2EDuLtjV9ZmmobhQ1hUQ3mQbxcayU2leI6UeDmthgwyuD5Z

