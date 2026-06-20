-- 003_create_plan_features.sql
-- Plan features: key-value design (NOT a pure junction table).
-- feature_key TEXT + value JSONB allows flexible feature configuration per plan.

CREATE TABLE plan_features (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  plan_id UUID NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
  feature_key TEXT NOT NULL,
  value JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (plan_id, feature_key)
);

-- Enable RLS: public read, service_role write
ALTER TABLE plan_features ENABLE ROW LEVEL SECURITY;

CREATE POLICY plan_features_select_policy ON plan_features
  FOR SELECT TO anon, authenticated USING (TRUE);

CREATE POLICY plan_features_service_role_policy ON plan_features
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);
