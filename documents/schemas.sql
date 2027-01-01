DROP SCHEMA "core", "meta_data" CASCADE;

CREATE SCHEMA "core";

CREATE SCHEMA "meta_data";

CREATE TYPE "event_type" AS ENUM (
  'analysis',
  'treatment'
);

CREATE TYPE "document_sources" AS ENUM (
  'mail',
  'website',
  'irl',
  'other'
);

CREATE TYPE "document_status" AS ENUM (
  'pending',
  'processed',
  'failed'
);

CREATE TYPE "utility_type" AS ENUM (
  'electricity',
  'hot_water',
  'cold_water',
  'heating',
  'major_repairs',
  'gas'
);

CREATE TYPE "house_names" AS ENUM (
  'main_house',
  'sub_house'
);

CREATE TABLE IF NOT EXISTS "core"."users" (
  "user_id" integer PRIMARY KEY,
  "first_name" varchar(32) NOT NULL,
  "last_name" varchar(32) NOT NULL,
  "access_lvl" integer NOT NULL
);

CREATE TABLE IF NOT EXISTS "core"."medical_results" (
  "result_id" integer PRIMARY KEY,
  "event_id" integer NOT NULL,
  "indicator" varchar(64) NOT NULL,
  "value" numeric NOT NULL,
  "unit" varchar(24)
);

CREATE TABLE IF NOT EXISTS "core"."clinics" (
  "clinic_id" integer PRIMARY KEY,
  "name" varchar(96) NOT NULL,
  "address" varchar(128) NOT NULL,
  "phone" varchar(32)
);

CREATE TABLE IF NOT EXISTS "core"."procedures" (
  "procedure_id" integer PRIMARY KEY,
  "name" varchar(128) NOT NULL,
  "specialty" varchar(64)
);

CREATE TABLE IF NOT EXISTS "core"."dim_date" (
  "date_id" integer PRIMARY KEY,
  "date" date NOT NULL,
  "year" integer NOT NULL,
  "month" integer NOT NULL,
  "quarter" smallint NOT NULL,
  "dow" varchar(10) NOT NULL
);

CREATE TABLE IF NOT EXISTS "core"."medical_events" (
  "fact_event_id" integer PRIMARY KEY,
  "fact_user_id" integer NOT NULL,
  "fact_clinic_id" integer NOT NULL,
  "fact_procedure_id" integer NOT NULL,
  "fact_date_id" integer NOT NULL,
  "fact_type" event_type NOT NULL,
  "fact_cost" integer NOT NULL
);

CREATE TABLE IF NOT EXISTS "core"."utility_events" (
  "event_id" integer PRIMARY KEY,
  "date_id" integer NOT NULL,
  "cost" integer NOT NULL,
  "house_name" house_names NOT NULL,
  "type" utility_type NOT NULL
);

CREATE TABLE IF NOT EXISTS "meta_data"."documents" (
  "id" integer PRIMARY KEY,
  "started_at" timestamp NOT NULL,
  "uploaded_at" timestamp NOT NULL,
  "s3_key" string NOT NULL,
  "source" document_sources NOT NULL,
  "status" document_status NOT NULL
);

ALTER TABLE "core"."medical_events" ADD FOREIGN KEY ("fact_event_id") REFERENCES "core"."medical_results" ("event_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "core"."medical_events" ADD FOREIGN KEY ("fact_user_id") REFERENCES "core"."users" ("user_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "core"."medical_events" ADD FOREIGN KEY ("fact_clinic_id") REFERENCES "core"."clinics" ("clinic_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "core"."medical_events" ADD FOREIGN KEY ("fact_procedure_id") REFERENCES "core"."procedures" ("procedure_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "core"."medical_events" ADD FOREIGN KEY ("fact_date_id") REFERENCES "core"."dim_date" ("date_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "core"."utility_events" ADD FOREIGN KEY ("date_id") REFERENCES "core"."dim_date" ("date_id") DEFERRABLE INITIALLY IMMEDIATE;