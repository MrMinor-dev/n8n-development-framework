-- Shared health log, workflow registry and remediation log used by every workflow
-- Reconstructed from the live schema on 2026-09-29 (read-only). Constraints and indexes included; data not.

CREATE TABLE public.haios_health_checks (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  component character varying(100) NOT NULL,
  workflow_id character varying(50) NOT NULL,
  execution_id character varying(50),
  node_name character varying(200),
  layer character varying(20) DEFAULT 'AOS'::character varying NOT NULL,
  business_id character varying(50) DEFAULT 'mrminor'::character varying,
  state character varying(20) NOT NULL,
  error_message text,
  raw_result jsonb,
  duration_ms integer,
  timestamp timestamp with time zone DEFAULT now() NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT haios_health_checks_state_check CHECK (((state)::text = ANY (ARRAY[('ok'::character varying)::text, ('error'::character varying)::text, ('warning'::character varying)::text, ('degraded'::character varying)::text, ('missed'::character varying)::text]))),
  CONSTRAINT haios_health_checks_pkey PRIMARY KEY (id)
);
CREATE INDEX idx_hc_component ON public.haios_health_checks USING btree (component, "timestamp" DESC);
CREATE INDEX idx_hc_state_time ON public.haios_health_checks USING btree (state, "timestamp" DESC);
CREATE INDEX idx_hc_workflow_state ON public.haios_health_checks USING btree (workflow_id, state, "timestamp" DESC);
ALTER TABLE public.haios_health_checks ENABLE ROW LEVEL SECURITY;


CREATE TABLE public.haios_workflow_registry (
  workflow_id character varying(50) NOT NULL,
  name character varying(100) NOT NULL,
  layer character varying(20) NOT NULL,
  category character varying(50),
  is_killable boolean DEFAULT true,
  description text,
  created_at timestamp with time zone DEFAULT now(),
  liveness_window_hours integer,
  CONSTRAINT valid_layer CHECK (((layer)::text = ANY (ARRAY[('haios'::character varying)::text, ('aos'::character varying)::text, ('agency'::character varying)::text]))),
  CONSTRAINT haios_workflow_registry_pkey PRIMARY KEY (workflow_id)
);
ALTER TABLE public.haios_workflow_registry ENABLE ROW LEVEL SECURITY;


CREATE TABLE public.haios_remediation_log (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  workflow_id character varying NOT NULL,
  workflow_name character varying NOT NULL,
  detection_type character varying NOT NULL,
  error_summary text,
  prompt_path text,
  prompt_content text,
  status character varying DEFAULT 'pending'::character varying NOT NULL,
  detected_at timestamp with time zone DEFAULT now() NOT NULL,
  resolved_at timestamp with time zone,
  resolution_notes text,
  business_id character varying DEFAULT 'mrminor'::character varying NOT NULL,
  CONSTRAINT haios_remediation_log_detection_type_check CHECK (((detection_type)::text = ANY (ARRAY['repeated_error'::text, 'silent_failure'::text, 'recurring'::text, 'security_issue'::text, 'doc_inactive_workflow'::text, 'doc_cc_artifact_misplaced'::text, 'doc_snapshot_bloat'::text, 'doc_missing_readme'::text, 'cc_config_drift'::text, 'cc_config_ap_graduation'::text, 'registry_classification_gap'::text]))),
  CONSTRAINT haios_remediation_log_status_check CHECK (((status)::text = ANY (ARRAY[('pending'::character varying)::text, ('fixed'::character varying)::text, ('dismissed'::character varying)::text, ('auto_resolved'::character varying)::text, ('abandoned'::character varying)::text]))),
  CONSTRAINT haios_remediation_log_pkey PRIMARY KEY (id)
);
CREATE INDEX idx_remediation_status_time ON public.haios_remediation_log USING btree (status, detected_at);
CREATE INDEX idx_remediation_workflow_status ON public.haios_remediation_log USING btree (workflow_id, status);
ALTER TABLE public.haios_remediation_log ENABLE ROW LEVEL SECURITY;

