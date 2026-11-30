-- WDC schema-only baseline captured from production on 2026-11-30.

-- Source project: xgvulkoqtqvgyprggvay. No users, records or files included.

-- Apply only to an EMPTY staging/local database. Never apply to production.

SET search_path = public, extensions;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

CREATE TYPE public."custody_event_type" AS ENUM ('collected', 'field_jacketed', 'transferred_to_lab', 'in_preparation', 'preparation_complete', 'cataloged', 'in_storage', 'on_loan', 'returned', 'on_exhibit', 'condition_note', 'other');

CREATE TYPE public."user_role" AS ENUM ('intern', 'staff', 'registrar', 'management', 'researcher', 'admin');

CREATE TABLE public."audit_log" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "table_name" text NOT NULL,
  "record_id" uuid NOT NULL,
  "operation" text NOT NULL,
  "old_data" jsonb,
  "new_data" jsonb,
  "changed_by" uuid,
  "changed_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."custody_events" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "occurrence_id" uuid NOT NULL,
  "event_type" custody_event_type NOT NULL,
  "handler" text,
  "location" text,
  "condition" text,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_by" uuid
);

CREATE TABLE public."elements" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "name" text NOT NULL,
  "display_order" integer DEFAULT 100 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."formations" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "name" text NOT NULL,
  "display_order" integer DEFAULT 100 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."genera" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "name" text NOT NULL,
  "symbol" text NOT NULL,
  "category" text,
  "pbdb_taxon_no" integer,
  "gbif_key" integer,
  "display_order" integer DEFAULT 100 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "kingdom" text DEFAULT 'Animalia'::text,
  "phylum" text,
  "class" text,
  "order" text,
  "family" text
);

CREATE TABLE public."intake_jobs" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "storage_path" text NOT NULL,
  "filename" text,
  "status" text DEFAULT 'queued'::text NOT NULL,
  "extracted" jsonb,
  "reviewed" jsonb,
  "error" text,
  "committed_ids" uuid[] DEFAULT '{}'::uuid[] NOT NULL,
  "created_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."locations" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "site_code" text NOT NULL,
  "site_name" text,
  "verbatim_locality" text,
  "decimal_latitude" numeric(10,7),
  "decimal_longitude" numeric(10,7),
  "geodetic_datum" text DEFAULT 'WGS84'::text,
  "marker_1_label" text,
  "marker_2_label" text,
  "associated_taxa" text[] DEFAULT '{}'::text[],
  "formation" text,
  "epoch" text,
  "location_remarks" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_by" uuid,
  "is_archived" boolean DEFAULT false NOT NULL
);

CREATE TABLE public."media" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "occurrence_id" uuid NOT NULL,
  "storage_path" text NOT NULL,
  "filename" text NOT NULL,
  "sequence_number" integer DEFAULT 1 NOT NULL,
  "media_type" text DEFAULT 'StillImage'::text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_by" uuid
);

CREATE TABLE public."occurrences" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "institution_code" text DEFAULT 'WDC'::text NOT NULL,
  "collection_code" text DEFAULT 'FIELD'::text,
  "catalogNumber" text NOT NULL,
  "basis_of_record" text DEFAULT 'FossilSpecimen'::text NOT NULL,
  "occurrence_id" text,
  "recordedBy" text,
  "occurrence_status" text DEFAULT 'present'::text,
  "occurrence_remarks" text,
  "associated_occurrences" text,
  "associated_media" text,
  "preparations" text[] DEFAULT '{}'::text[],
  "chemicals_applied" text[] DEFAULT '{}'::text[],
  "eventDate" date,
  "event_remarks" text,
  "location_id" uuid,
  "decimal_latitude" numeric(10,7),
  "decimal_longitude" numeric(10,7),
  "verbatim_locality" text,
  "verbatim_coordinates" text,
  "earliest_period_or_lowest_system" text,
  "latest_period_or_highest_system" text,
  "earliest_epoch_or_lowest_series" text,
  "latest_epoch_or_highest_series" text,
  "formation" text,
  "member" text,
  "bed" text,
  "lowest_biostratigraphic_zone" text,
  "lithologic_description" text,
  "scientific_name" text,
  "kingdom" text DEFAULT 'Animalia'::text,
  "phylum" text,
  "class" text,
  "order" text,
  "family" text,
  "genus" text,
  "specific_epithet" text,
  "taxon_remarks" text,
  "identification_remarks" text,
  "type_status" text,
  "identified_by" text,
  "verbatim_element" text,
  "element_side" text,
  "element_remarks" text,
  "in_situ" text,
  "approx_position_known" text,
  "bone_missing_pct" text,
  "pre_depositional_pct" text,
  "pre_depositional_condition" text[] DEFAULT '{}'::text[],
  "current_condition" text[] DEFAULT '{}'::text[],
  "orientation_degrees" numeric,
  "plunge_degrees" numeric,
  "max_length_cm" numeric,
  "mid_width_cm" numeric,
  "radial_measurements" jsonb DEFAULT '{"A": {"m1": "", "m2": ""}, "B": {"m1": "", "m2": ""}, "C": {"m1": "", "m2": ""}, "D": {"m1": "", "m2": ""}}'::jsonb,
  "radial_point_count" integer DEFAULT 1,
  "date_mapped" date,
  "mapped_by" text,
  "physical_map_date" date,
  "placed_on_map_by" text,
  "ready_for_removal" text,
  "date_collected" date,
  "collected_by" text,
  "intern_staff" text,
  "partially_removed" boolean DEFAULT false,
  "removal_method" text,
  "temp_storage_location" text,
  "collection_date" date,
  "staff_signature" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_by" uuid,
  "sync_status" text DEFAULT 'synced'::text,
  "acquisition_method" text,
  "acquisition_source" text,
  "acquisition_date" date,
  "provenance_remarks" text
);

CREATE TABLE public."profiles" (
  "id" uuid NOT NULL,
  "email" text NOT NULL,
  "full_name" text,
  "role" user_role DEFAULT 'intern'::user_role NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "phone" text,
  "mailing_address" text
);

CREATE TABLE public."taxa" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "formation_id" uuid,
  "epoch" text,
  "scientific_name" text NOT NULL,
  "common_name" text,
  "icon_slug" text,
  "display_order" integer DEFAULT 100 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "genus_id" uuid,
  "code" text,
  "category" text,
  "pbdb_taxon_no" integer,
  "gbif_key" integer
);

CREATE TABLE public."vocabularies" (
  "id" uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
  "kind" text NOT NULL,
  "value" text NOT NULL,
  "display_order" integer DEFAULT 100 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id);

ALTER TABLE public."locations" ADD CONSTRAINT "locations_pkey" PRIMARY KEY (id);

ALTER TABLE public."occurrences" ADD CONSTRAINT "occurrences_pkey" PRIMARY KEY (id);

ALTER TABLE public."custody_events" ADD CONSTRAINT "custody_events_pkey" PRIMARY KEY (id);

ALTER TABLE public."media" ADD CONSTRAINT "media_pkey" PRIMARY KEY (id);

ALTER TABLE public."audit_log" ADD CONSTRAINT "audit_log_pkey" PRIMARY KEY (id);

ALTER TABLE public."intake_jobs" ADD CONSTRAINT "intake_jobs_pkey" PRIMARY KEY (id);

ALTER TABLE public."formations" ADD CONSTRAINT "formations_name_key" UNIQUE (name);

ALTER TABLE public."formations" ADD CONSTRAINT "formations_pkey" PRIMARY KEY (id);

ALTER TABLE public."taxa" ADD CONSTRAINT "taxa_formation_id_epoch_scientific_name_key" UNIQUE (formation_id, epoch, scientific_name);

ALTER TABLE public."taxa" ADD CONSTRAINT "taxa_pkey" PRIMARY KEY (id);

ALTER TABLE public."elements" ADD CONSTRAINT "elements_name_key" UNIQUE (name);

ALTER TABLE public."elements" ADD CONSTRAINT "elements_pkey" PRIMARY KEY (id);

ALTER TABLE public."vocabularies" ADD CONSTRAINT "vocabularies_kind_value_key" UNIQUE (kind, value);

ALTER TABLE public."vocabularies" ADD CONSTRAINT "vocabularies_pkey" PRIMARY KEY (id);

ALTER TABLE public."genera" ADD CONSTRAINT "genera_name_key" UNIQUE (name);

ALTER TABLE public."genera" ADD CONSTRAINT "genera_pkey" PRIMARY KEY (id);

ALTER TABLE public."genera" ADD CONSTRAINT "genera_symbol_key" UNIQUE (symbol);

ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public."locations" ADD CONSTRAINT "locations_created_by_fkey" FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;

ALTER TABLE public."occurrences" ADD CONSTRAINT "occurrences_created_by_fkey" FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;

ALTER TABLE public."occurrences" ADD CONSTRAINT "occurrences_location_id_fkey" FOREIGN KEY (location_id) REFERENCES locations(id);

ALTER TABLE public."custody_events" ADD CONSTRAINT "custody_events_created_by_fkey" FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;

ALTER TABLE public."custody_events" ADD CONSTRAINT "custody_events_occurrence_id_fkey" FOREIGN KEY (occurrence_id) REFERENCES occurrences(id) ON DELETE CASCADE;

ALTER TABLE public."media" ADD CONSTRAINT "media_created_by_fkey" FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;

ALTER TABLE public."media" ADD CONSTRAINT "media_occurrence_id_fkey" FOREIGN KEY (occurrence_id) REFERENCES occurrences(id) ON DELETE CASCADE;

ALTER TABLE public."audit_log" ADD CONSTRAINT "audit_log_changed_by_fkey" FOREIGN KEY (changed_by) REFERENCES profiles(id) ON DELETE SET NULL;

ALTER TABLE public."intake_jobs" ADD CONSTRAINT "intake_jobs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES profiles(id) ON DELETE SET NULL;

ALTER TABLE public."taxa" ADD CONSTRAINT "taxa_formation_id_fkey" FOREIGN KEY (formation_id) REFERENCES formations(id) ON DELETE CASCADE;

ALTER TABLE public."taxa" ADD CONSTRAINT "taxa_genus_id_fkey" FOREIGN KEY (genus_id) REFERENCES genera(id);

CREATE UNIQUE INDEX occurrences_catalog_unique ON public.occurrences USING btree ("catalogNumber") WHERE ("catalogNumber" IS NOT NULL);

CREATE INDEX audit_log_record_idx ON public.audit_log USING btree (table_name, record_id, changed_at DESC);

CREATE INDEX audit_log_user_idx ON public.audit_log USING btree (changed_by, changed_at DESC);

CREATE INDEX intake_jobs_status_idx ON public.intake_jobs USING btree (status, created_at DESC);

CREATE INDEX taxa_formation_idx ON public.taxa USING btree (formation_id);

CREATE INDEX genera_symbol_idx ON public.genera USING btree (symbol);

CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  new.updated_at = now();
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION public.my_role()
 RETURNS user_role
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
  select role from profiles where id = auth.uid();
$function$;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into profiles (id, email, full_name)
  values (new.id, new.email, new.raw_user_meta_data->>'full_name');
  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION public.audit_trigger()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into audit_log (table_name, record_id, operation, old_data, new_data, changed_by)
  values (
    TG_TABLE_NAME,
    coalesce((new).id, (old).id),
    TG_OP,
    case when TG_OP = 'INSERT' then null else to_jsonb(old) end,
    case when TG_OP = 'DELETE' then null else to_jsonb(new) end,
    auth.uid()
  );
  return coalesce(new, old);
end;
$function$;

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();

CREATE TRIGGER locations_updated_at BEFORE UPDATE ON public.locations FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER occurrences_updated_at BEFORE UPDATE ON public.occurrences FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER locations_audit AFTER INSERT OR DELETE OR UPDATE ON public.locations FOR EACH ROW EXECUTE FUNCTION audit_trigger();

CREATE TRIGGER occurrences_audit AFTER INSERT OR DELETE OR UPDATE ON public.occurrences FOR EACH ROW EXECUTE FUNCTION audit_trigger();

CREATE TRIGGER formations_updated_at BEFORE UPDATE ON public.formations FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER taxa_updated_at BEFORE UPDATE ON public.taxa FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER elements_updated_at BEFORE UPDATE ON public.elements FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER vocabularies_updated_at BEFORE UPDATE ON public.vocabularies FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER genera_updated_at BEFORE UPDATE ON public.genera FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER intake_jobs_updated_at BEFORE UPDATE ON public.intake_jobs FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE public."profiles" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."locations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."occurrences" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."custody_events" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."media" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."audit_log" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."intake_jobs" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."formations" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."taxa" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."elements" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."vocabularies" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."genera" ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Create locations" ON "public"."locations" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((my_role() = ANY (ARRAY['intern'::user_role, 'staff'::user_role, 'registrar'::user_role, 'management'::user_role, 'admin'::user_role])));

CREATE POLICY "Edit locations" ON "public"."locations" AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((my_role() = ANY (ARRAY['intern'::user_role, 'staff'::user_role, 'registrar'::user_role, 'management'::user_role, 'admin'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['intern'::user_role, 'staff'::user_role, 'registrar'::user_role, 'management'::user_role, 'admin'::user_role])));

CREATE POLICY "Read genera" ON "public"."genera" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Manage genera" ON "public"."genera" AS PERMISSIVE FOR ALL TO "authenticated" USING ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role])));

CREATE POLICY "Read audit log" ON "public"."audit_log" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role, 'registrar'::user_role])));

CREATE POLICY "Read formations" ON "public"."formations" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Manage formations" ON "public"."formations" AS PERMISSIVE FOR ALL TO "authenticated" USING ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role])));

CREATE POLICY "Read taxa" ON "public"."taxa" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Manage taxa" ON "public"."taxa" AS PERMISSIVE FOR ALL TO "authenticated" USING ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role])));

CREATE POLICY "Read elements" ON "public"."elements" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Manage elements" ON "public"."elements" AS PERMISSIVE FOR ALL TO "authenticated" USING ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role])));

CREATE POLICY "Read vocabularies" ON "public"."vocabularies" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Users edit own; staff/management edit any" ON "public"."occurrences" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((created_by = auth.uid()) OR (my_role() = ANY (ARRAY['staff'::user_role, 'management'::user_role, 'admin'::user_role]))));

CREATE POLICY "Read intake" ON "public"."intake_jobs" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Create intake" ON "public"."intake_jobs" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((my_role() = ANY (ARRAY['intern'::user_role, 'staff'::user_role, 'management'::user_role, 'admin'::user_role])));

CREATE POLICY "Update intake" ON "public"."intake_jobs" AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((my_role() = ANY (ARRAY['intern'::user_role, 'staff'::user_role, 'management'::user_role, 'admin'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['intern'::user_role, 'staff'::user_role, 'management'::user_role, 'admin'::user_role])));

CREATE POLICY "Delete intake" ON "public"."intake_jobs" AS PERMISSIVE FOR DELETE TO "authenticated" USING ((my_role() = ANY (ARRAY['management'::user_role, 'admin'::user_role])));

CREATE POLICY "Upload to intake bucket" ON "storage"."objects" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((bucket_id = 'intake'::text));

CREATE POLICY "Read from intake bucket" ON "storage"."objects" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((bucket_id = 'intake'::text));

CREATE POLICY "Manage vocabularies" ON "public"."vocabularies" AS PERMISSIVE FOR ALL TO "authenticated" USING ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role]))) WITH CHECK ((my_role() = ANY (ARRAY['admin'::user_role, 'management'::user_role])));

CREATE POLICY "Read from media bucket" ON "storage"."objects" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((bucket_id = 'media'::text));

CREATE POLICY "Managers delete from media bucket" ON "storage"."objects" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((bucket_id = 'media'::text) AND (my_role() = ANY (ARRAY['management'::user_role, 'admin'::user_role]))));

CREATE POLICY "Read all profiles" ON "public"."profiles" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Update own profile" ON "public"."profiles" AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((id = auth.uid()));

CREATE POLICY "Read locations" ON "public"."locations" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Admins delete locations" ON "public"."locations" AS PERMISSIVE FOR DELETE TO "authenticated" USING ((my_role() = 'admin'::user_role));

CREATE POLICY "Read occurrences" ON "public"."occurrences" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Create occurrences" ON "public"."occurrences" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((auth.uid() IS NOT NULL));

CREATE POLICY "Admins delete occurrences" ON "public"."occurrences" AS PERMISSIVE FOR DELETE TO "authenticated" USING ((my_role() = 'admin'::user_role));

CREATE POLICY "Read custody events" ON "public"."custody_events" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Create custody events" ON "public"."custody_events" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((auth.uid() IS NOT NULL));

CREATE POLICY "Read media" ON "public"."media" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "Upload media" ON "public"."media" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((auth.uid() IS NOT NULL));

CREATE POLICY "Managers delete media" ON "public"."media" AS PERMISSIVE FOR DELETE TO "authenticated" USING ((my_role() = ANY (ARRAY['management'::user_role, 'admin'::user_role])));

CREATE POLICY "Upload to media bucket" ON "storage"."objects" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((bucket_id = 'media'::text));

REVOKE ALL ON TABLE public."profiles" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."locations" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."occurrences" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."custody_events" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."media" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."audit_log" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."intake_jobs" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."formations" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."taxa" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."elements" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."vocabularies" FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public."genera" FROM PUBLIC, anon, authenticated, service_role;

GRANT INSERT ON TABLE public."profiles" TO "anon";

GRANT SELECT ON TABLE public."profiles" TO "anon";

GRANT UPDATE ON TABLE public."profiles" TO "anon";

GRANT DELETE ON TABLE public."profiles" TO "anon";

GRANT TRUNCATE ON TABLE public."profiles" TO "anon";

GRANT REFERENCES ON TABLE public."profiles" TO "anon";

GRANT TRIGGER ON TABLE public."profiles" TO "anon";

GRANT MAINTAIN ON TABLE public."profiles" TO "anon";

GRANT INSERT ON TABLE public."profiles" TO "authenticated";

GRANT SELECT ON TABLE public."profiles" TO "authenticated";

GRANT UPDATE ON TABLE public."profiles" TO "authenticated";

GRANT DELETE ON TABLE public."profiles" TO "authenticated";

GRANT TRUNCATE ON TABLE public."profiles" TO "authenticated";

GRANT REFERENCES ON TABLE public."profiles" TO "authenticated";

GRANT TRIGGER ON TABLE public."profiles" TO "authenticated";

GRANT MAINTAIN ON TABLE public."profiles" TO "authenticated";

GRANT INSERT ON TABLE public."profiles" TO "service_role";

GRANT SELECT ON TABLE public."profiles" TO "service_role";

GRANT UPDATE ON TABLE public."profiles" TO "service_role";

GRANT DELETE ON TABLE public."profiles" TO "service_role";

GRANT TRUNCATE ON TABLE public."profiles" TO "service_role";

GRANT REFERENCES ON TABLE public."profiles" TO "service_role";

GRANT TRIGGER ON TABLE public."profiles" TO "service_role";

GRANT MAINTAIN ON TABLE public."profiles" TO "service_role";

GRANT INSERT ON TABLE public."locations" TO "anon";

GRANT SELECT ON TABLE public."locations" TO "anon";

GRANT UPDATE ON TABLE public."locations" TO "anon";

GRANT DELETE ON TABLE public."locations" TO "anon";

GRANT TRUNCATE ON TABLE public."locations" TO "anon";

GRANT REFERENCES ON TABLE public."locations" TO "anon";

GRANT TRIGGER ON TABLE public."locations" TO "anon";

GRANT MAINTAIN ON TABLE public."locations" TO "anon";

GRANT INSERT ON TABLE public."locations" TO "authenticated";

GRANT SELECT ON TABLE public."locations" TO "authenticated";

GRANT UPDATE ON TABLE public."locations" TO "authenticated";

GRANT DELETE ON TABLE public."locations" TO "authenticated";

GRANT TRUNCATE ON TABLE public."locations" TO "authenticated";

GRANT REFERENCES ON TABLE public."locations" TO "authenticated";

GRANT TRIGGER ON TABLE public."locations" TO "authenticated";

GRANT MAINTAIN ON TABLE public."locations" TO "authenticated";

GRANT INSERT ON TABLE public."locations" TO "service_role";

GRANT SELECT ON TABLE public."locations" TO "service_role";

GRANT UPDATE ON TABLE public."locations" TO "service_role";

GRANT DELETE ON TABLE public."locations" TO "service_role";

GRANT TRUNCATE ON TABLE public."locations" TO "service_role";

GRANT REFERENCES ON TABLE public."locations" TO "service_role";

GRANT TRIGGER ON TABLE public."locations" TO "service_role";

GRANT MAINTAIN ON TABLE public."locations" TO "service_role";

GRANT INSERT ON TABLE public."occurrences" TO "anon";

GRANT SELECT ON TABLE public."occurrences" TO "anon";

GRANT UPDATE ON TABLE public."occurrences" TO "anon";

GRANT DELETE ON TABLE public."occurrences" TO "anon";

GRANT TRUNCATE ON TABLE public."occurrences" TO "anon";

GRANT REFERENCES ON TABLE public."occurrences" TO "anon";

GRANT TRIGGER ON TABLE public."occurrences" TO "anon";

GRANT MAINTAIN ON TABLE public."occurrences" TO "anon";

GRANT INSERT ON TABLE public."occurrences" TO "authenticated";

GRANT SELECT ON TABLE public."occurrences" TO "authenticated";

GRANT UPDATE ON TABLE public."occurrences" TO "authenticated";

GRANT DELETE ON TABLE public."occurrences" TO "authenticated";

GRANT TRUNCATE ON TABLE public."occurrences" TO "authenticated";

GRANT REFERENCES ON TABLE public."occurrences" TO "authenticated";

GRANT TRIGGER ON TABLE public."occurrences" TO "authenticated";

GRANT MAINTAIN ON TABLE public."occurrences" TO "authenticated";

GRANT INSERT ON TABLE public."occurrences" TO "service_role";

GRANT SELECT ON TABLE public."occurrences" TO "service_role";

GRANT UPDATE ON TABLE public."occurrences" TO "service_role";

GRANT DELETE ON TABLE public."occurrences" TO "service_role";

GRANT TRUNCATE ON TABLE public."occurrences" TO "service_role";

GRANT REFERENCES ON TABLE public."occurrences" TO "service_role";

GRANT TRIGGER ON TABLE public."occurrences" TO "service_role";

GRANT MAINTAIN ON TABLE public."occurrences" TO "service_role";

GRANT INSERT ON TABLE public."custody_events" TO "anon";

GRANT SELECT ON TABLE public."custody_events" TO "anon";

GRANT UPDATE ON TABLE public."custody_events" TO "anon";

GRANT DELETE ON TABLE public."custody_events" TO "anon";

GRANT TRUNCATE ON TABLE public."custody_events" TO "anon";

GRANT REFERENCES ON TABLE public."custody_events" TO "anon";

GRANT TRIGGER ON TABLE public."custody_events" TO "anon";

GRANT MAINTAIN ON TABLE public."custody_events" TO "anon";

GRANT INSERT ON TABLE public."custody_events" TO "authenticated";

GRANT SELECT ON TABLE public."custody_events" TO "authenticated";

GRANT UPDATE ON TABLE public."custody_events" TO "authenticated";

GRANT DELETE ON TABLE public."custody_events" TO "authenticated";

GRANT TRUNCATE ON TABLE public."custody_events" TO "authenticated";

GRANT REFERENCES ON TABLE public."custody_events" TO "authenticated";

GRANT TRIGGER ON TABLE public."custody_events" TO "authenticated";

GRANT MAINTAIN ON TABLE public."custody_events" TO "authenticated";

GRANT INSERT ON TABLE public."custody_events" TO "service_role";

GRANT SELECT ON TABLE public."custody_events" TO "service_role";

GRANT UPDATE ON TABLE public."custody_events" TO "service_role";

GRANT DELETE ON TABLE public."custody_events" TO "service_role";

GRANT TRUNCATE ON TABLE public."custody_events" TO "service_role";

GRANT REFERENCES ON TABLE public."custody_events" TO "service_role";

GRANT TRIGGER ON TABLE public."custody_events" TO "service_role";

GRANT MAINTAIN ON TABLE public."custody_events" TO "service_role";

GRANT INSERT ON TABLE public."media" TO "anon";

GRANT SELECT ON TABLE public."media" TO "anon";

GRANT UPDATE ON TABLE public."media" TO "anon";

GRANT DELETE ON TABLE public."media" TO "anon";

GRANT TRUNCATE ON TABLE public."media" TO "anon";

GRANT REFERENCES ON TABLE public."media" TO "anon";

GRANT TRIGGER ON TABLE public."media" TO "anon";

GRANT MAINTAIN ON TABLE public."media" TO "anon";

GRANT INSERT ON TABLE public."media" TO "authenticated";

GRANT SELECT ON TABLE public."media" TO "authenticated";

GRANT UPDATE ON TABLE public."media" TO "authenticated";

GRANT DELETE ON TABLE public."media" TO "authenticated";

GRANT TRUNCATE ON TABLE public."media" TO "authenticated";

GRANT REFERENCES ON TABLE public."media" TO "authenticated";

GRANT TRIGGER ON TABLE public."media" TO "authenticated";

GRANT MAINTAIN ON TABLE public."media" TO "authenticated";

GRANT INSERT ON TABLE public."media" TO "service_role";

GRANT SELECT ON TABLE public."media" TO "service_role";

GRANT UPDATE ON TABLE public."media" TO "service_role";

GRANT DELETE ON TABLE public."media" TO "service_role";

GRANT TRUNCATE ON TABLE public."media" TO "service_role";

GRANT REFERENCES ON TABLE public."media" TO "service_role";

GRANT TRIGGER ON TABLE public."media" TO "service_role";

GRANT MAINTAIN ON TABLE public."media" TO "service_role";

GRANT INSERT ON TABLE public."audit_log" TO "anon";

GRANT SELECT ON TABLE public."audit_log" TO "anon";

GRANT UPDATE ON TABLE public."audit_log" TO "anon";

GRANT DELETE ON TABLE public."audit_log" TO "anon";

GRANT TRUNCATE ON TABLE public."audit_log" TO "anon";

GRANT REFERENCES ON TABLE public."audit_log" TO "anon";

GRANT TRIGGER ON TABLE public."audit_log" TO "anon";

GRANT MAINTAIN ON TABLE public."audit_log" TO "anon";

GRANT INSERT ON TABLE public."audit_log" TO "authenticated";

GRANT SELECT ON TABLE public."audit_log" TO "authenticated";

GRANT UPDATE ON TABLE public."audit_log" TO "authenticated";

GRANT DELETE ON TABLE public."audit_log" TO "authenticated";

GRANT TRUNCATE ON TABLE public."audit_log" TO "authenticated";

GRANT REFERENCES ON TABLE public."audit_log" TO "authenticated";

GRANT TRIGGER ON TABLE public."audit_log" TO "authenticated";

GRANT MAINTAIN ON TABLE public."audit_log" TO "authenticated";

GRANT INSERT ON TABLE public."audit_log" TO "service_role";

GRANT SELECT ON TABLE public."audit_log" TO "service_role";

GRANT UPDATE ON TABLE public."audit_log" TO "service_role";

GRANT DELETE ON TABLE public."audit_log" TO "service_role";

GRANT TRUNCATE ON TABLE public."audit_log" TO "service_role";

GRANT REFERENCES ON TABLE public."audit_log" TO "service_role";

GRANT TRIGGER ON TABLE public."audit_log" TO "service_role";

GRANT MAINTAIN ON TABLE public."audit_log" TO "service_role";

GRANT INSERT ON TABLE public."intake_jobs" TO "anon";

GRANT SELECT ON TABLE public."intake_jobs" TO "anon";

GRANT UPDATE ON TABLE public."intake_jobs" TO "anon";

GRANT DELETE ON TABLE public."intake_jobs" TO "anon";

GRANT TRUNCATE ON TABLE public."intake_jobs" TO "anon";

GRANT REFERENCES ON TABLE public."intake_jobs" TO "anon";

GRANT TRIGGER ON TABLE public."intake_jobs" TO "anon";

GRANT MAINTAIN ON TABLE public."intake_jobs" TO "anon";

GRANT INSERT ON TABLE public."intake_jobs" TO "authenticated";

GRANT SELECT ON TABLE public."intake_jobs" TO "authenticated";

GRANT UPDATE ON TABLE public."intake_jobs" TO "authenticated";

GRANT DELETE ON TABLE public."intake_jobs" TO "authenticated";

GRANT TRUNCATE ON TABLE public."intake_jobs" TO "authenticated";

GRANT REFERENCES ON TABLE public."intake_jobs" TO "authenticated";

GRANT TRIGGER ON TABLE public."intake_jobs" TO "authenticated";

GRANT MAINTAIN ON TABLE public."intake_jobs" TO "authenticated";

GRANT INSERT ON TABLE public."intake_jobs" TO "service_role";

GRANT SELECT ON TABLE public."intake_jobs" TO "service_role";

GRANT UPDATE ON TABLE public."intake_jobs" TO "service_role";

GRANT DELETE ON TABLE public."intake_jobs" TO "service_role";

GRANT TRUNCATE ON TABLE public."intake_jobs" TO "service_role";

GRANT REFERENCES ON TABLE public."intake_jobs" TO "service_role";

GRANT TRIGGER ON TABLE public."intake_jobs" TO "service_role";

GRANT MAINTAIN ON TABLE public."intake_jobs" TO "service_role";

GRANT INSERT ON TABLE public."formations" TO "anon";

GRANT SELECT ON TABLE public."formations" TO "anon";

GRANT UPDATE ON TABLE public."formations" TO "anon";

GRANT DELETE ON TABLE public."formations" TO "anon";

GRANT TRUNCATE ON TABLE public."formations" TO "anon";

GRANT REFERENCES ON TABLE public."formations" TO "anon";

GRANT TRIGGER ON TABLE public."formations" TO "anon";

GRANT MAINTAIN ON TABLE public."formations" TO "anon";

GRANT INSERT ON TABLE public."formations" TO "authenticated";

GRANT SELECT ON TABLE public."formations" TO "authenticated";

GRANT UPDATE ON TABLE public."formations" TO "authenticated";

GRANT DELETE ON TABLE public."formations" TO "authenticated";

GRANT TRUNCATE ON TABLE public."formations" TO "authenticated";

GRANT REFERENCES ON TABLE public."formations" TO "authenticated";

GRANT TRIGGER ON TABLE public."formations" TO "authenticated";

GRANT MAINTAIN ON TABLE public."formations" TO "authenticated";

GRANT INSERT ON TABLE public."formations" TO "service_role";

GRANT SELECT ON TABLE public."formations" TO "service_role";

GRANT UPDATE ON TABLE public."formations" TO "service_role";

GRANT DELETE ON TABLE public."formations" TO "service_role";

GRANT TRUNCATE ON TABLE public."formations" TO "service_role";

GRANT REFERENCES ON TABLE public."formations" TO "service_role";

GRANT TRIGGER ON TABLE public."formations" TO "service_role";

GRANT MAINTAIN ON TABLE public."formations" TO "service_role";

GRANT INSERT ON TABLE public."taxa" TO "anon";

GRANT SELECT ON TABLE public."taxa" TO "anon";

GRANT UPDATE ON TABLE public."taxa" TO "anon";

GRANT DELETE ON TABLE public."taxa" TO "anon";

GRANT TRUNCATE ON TABLE public."taxa" TO "anon";

GRANT REFERENCES ON TABLE public."taxa" TO "anon";

GRANT TRIGGER ON TABLE public."taxa" TO "anon";

GRANT MAINTAIN ON TABLE public."taxa" TO "anon";

GRANT INSERT ON TABLE public."taxa" TO "authenticated";

GRANT SELECT ON TABLE public."taxa" TO "authenticated";

GRANT UPDATE ON TABLE public."taxa" TO "authenticated";

GRANT DELETE ON TABLE public."taxa" TO "authenticated";

GRANT TRUNCATE ON TABLE public."taxa" TO "authenticated";

GRANT REFERENCES ON TABLE public."taxa" TO "authenticated";

GRANT TRIGGER ON TABLE public."taxa" TO "authenticated";

GRANT MAINTAIN ON TABLE public."taxa" TO "authenticated";

GRANT INSERT ON TABLE public."taxa" TO "service_role";

GRANT SELECT ON TABLE public."taxa" TO "service_role";

GRANT UPDATE ON TABLE public."taxa" TO "service_role";

GRANT DELETE ON TABLE public."taxa" TO "service_role";

GRANT TRUNCATE ON TABLE public."taxa" TO "service_role";

GRANT REFERENCES ON TABLE public."taxa" TO "service_role";

GRANT TRIGGER ON TABLE public."taxa" TO "service_role";

GRANT MAINTAIN ON TABLE public."taxa" TO "service_role";

GRANT INSERT ON TABLE public."elements" TO "anon";

GRANT SELECT ON TABLE public."elements" TO "anon";

GRANT UPDATE ON TABLE public."elements" TO "anon";

GRANT DELETE ON TABLE public."elements" TO "anon";

GRANT TRUNCATE ON TABLE public."elements" TO "anon";

GRANT REFERENCES ON TABLE public."elements" TO "anon";

GRANT TRIGGER ON TABLE public."elements" TO "anon";

GRANT MAINTAIN ON TABLE public."elements" TO "anon";

GRANT INSERT ON TABLE public."elements" TO "authenticated";

GRANT SELECT ON TABLE public."elements" TO "authenticated";

GRANT UPDATE ON TABLE public."elements" TO "authenticated";

GRANT DELETE ON TABLE public."elements" TO "authenticated";

GRANT TRUNCATE ON TABLE public."elements" TO "authenticated";

GRANT REFERENCES ON TABLE public."elements" TO "authenticated";

GRANT TRIGGER ON TABLE public."elements" TO "authenticated";

GRANT MAINTAIN ON TABLE public."elements" TO "authenticated";

GRANT INSERT ON TABLE public."elements" TO "service_role";

GRANT SELECT ON TABLE public."elements" TO "service_role";

GRANT UPDATE ON TABLE public."elements" TO "service_role";

GRANT DELETE ON TABLE public."elements" TO "service_role";

GRANT TRUNCATE ON TABLE public."elements" TO "service_role";

GRANT REFERENCES ON TABLE public."elements" TO "service_role";

GRANT TRIGGER ON TABLE public."elements" TO "service_role";

GRANT MAINTAIN ON TABLE public."elements" TO "service_role";

GRANT INSERT ON TABLE public."vocabularies" TO "anon";

GRANT SELECT ON TABLE public."vocabularies" TO "anon";

GRANT UPDATE ON TABLE public."vocabularies" TO "anon";

GRANT DELETE ON TABLE public."vocabularies" TO "anon";

GRANT TRUNCATE ON TABLE public."vocabularies" TO "anon";

GRANT REFERENCES ON TABLE public."vocabularies" TO "anon";

GRANT TRIGGER ON TABLE public."vocabularies" TO "anon";

GRANT MAINTAIN ON TABLE public."vocabularies" TO "anon";

GRANT INSERT ON TABLE public."vocabularies" TO "authenticated";

GRANT SELECT ON TABLE public."vocabularies" TO "authenticated";

GRANT UPDATE ON TABLE public."vocabularies" TO "authenticated";

GRANT DELETE ON TABLE public."vocabularies" TO "authenticated";

GRANT TRUNCATE ON TABLE public."vocabularies" TO "authenticated";

GRANT REFERENCES ON TABLE public."vocabularies" TO "authenticated";

GRANT TRIGGER ON TABLE public."vocabularies" TO "authenticated";

GRANT MAINTAIN ON TABLE public."vocabularies" TO "authenticated";

GRANT INSERT ON TABLE public."vocabularies" TO "service_role";

GRANT SELECT ON TABLE public."vocabularies" TO "service_role";

GRANT UPDATE ON TABLE public."vocabularies" TO "service_role";

GRANT DELETE ON TABLE public."vocabularies" TO "service_role";

GRANT TRUNCATE ON TABLE public."vocabularies" TO "service_role";

GRANT REFERENCES ON TABLE public."vocabularies" TO "service_role";

GRANT TRIGGER ON TABLE public."vocabularies" TO "service_role";

GRANT MAINTAIN ON TABLE public."vocabularies" TO "service_role";

GRANT INSERT ON TABLE public."genera" TO "anon";

GRANT SELECT ON TABLE public."genera" TO "anon";

GRANT UPDATE ON TABLE public."genera" TO "anon";

GRANT DELETE ON TABLE public."genera" TO "anon";

GRANT TRUNCATE ON TABLE public."genera" TO "anon";

GRANT REFERENCES ON TABLE public."genera" TO "anon";

GRANT TRIGGER ON TABLE public."genera" TO "anon";

GRANT MAINTAIN ON TABLE public."genera" TO "anon";

GRANT INSERT ON TABLE public."genera" TO "authenticated";

GRANT SELECT ON TABLE public."genera" TO "authenticated";

GRANT UPDATE ON TABLE public."genera" TO "authenticated";

GRANT DELETE ON TABLE public."genera" TO "authenticated";

GRANT TRUNCATE ON TABLE public."genera" TO "authenticated";

GRANT REFERENCES ON TABLE public."genera" TO "authenticated";

GRANT TRIGGER ON TABLE public."genera" TO "authenticated";

GRANT MAINTAIN ON TABLE public."genera" TO "authenticated";

GRANT INSERT ON TABLE public."genera" TO "service_role";

GRANT SELECT ON TABLE public."genera" TO "service_role";

GRANT UPDATE ON TABLE public."genera" TO "service_role";

GRANT DELETE ON TABLE public."genera" TO "service_role";

GRANT TRUNCATE ON TABLE public."genera" TO "service_role";

GRANT REFERENCES ON TABLE public."genera" TO "service_role";

GRANT TRIGGER ON TABLE public."genera" TO "service_role";

GRANT MAINTAIN ON TABLE public."genera" TO "service_role";

GRANT EXECUTE ON FUNCTION public."set_updated_at"() TO PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public."my_role"() TO PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public."handle_new_user"() TO PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public."audit_trigger"() TO PUBLIC, anon, authenticated, service_role;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types) VALUES ('media', 'media', false, NULL, NULL);

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types) VALUES ('intake', 'intake', false, NULL, NULL);

NOTIFY pgrst, 'reload schema';
