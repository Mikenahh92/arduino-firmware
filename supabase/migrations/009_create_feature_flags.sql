-- 009_create_feature_flags.sql
-- Feature flags: global feature toggles with JSONB values.

CREATE TABLE feature_flags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key TEXT NOT NULL UNIQUE,
  description TEXT,
  value JSONB NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable RLS: public read, service_role write
ALTER TABLE feature_flags ENABLE ROW LEVEL SECURITY;

CREATE POLICY feature_flags_select_policy ON feature_flags
  FOR SELECT TO anon, authenticated USING (TRUE);

CREATE POLICY feature_flags_service_role_policy ON feature_flags
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);

-- Updated_at trigger
CREATE TRIGGER feature_flags_updated_at
  BEFORE UPDATE ON feature_flags
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
