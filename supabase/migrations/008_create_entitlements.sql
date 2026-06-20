-- 008_create_entitlements.sql
-- Entitlements: concrete table with polymorphic source design.
-- source_type TEXT + source_id UUID (polymorphic ref to subscription/trial/etc.)

CREATE TABLE entitlements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  source_type TEXT NOT NULL,            -- 'plan', 'trial', 'promo', 'manual'
  source_id UUID,                        -- polymorphic ref to subscription/trial/etc.
  feature_key TEXT NOT NULL,
  value JSONB NOT NULL DEFAULT '{}',
  granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, feature_key)
);

-- Index: active entitlements for user
CREATE INDEX idx_entitlements_user_active
  ON entitlements (user_id)
  WHERE revoked_at IS NULL;

-- Index: expiry sweep
CREATE INDEX idx_entitlements_expires
  ON entitlements (expires_at)
  WHERE revoked_at IS NULL;

-- Enable RLS: users can only read own rows
ALTER TABLE entitlements ENABLE ROW LEVEL SECURITY;

CREATE POLICY entitlements_select_own_policy ON entitlements
  FOR SELECT TO authenticated USING (user_id = auth.uid());

CREATE POLICY entitlements_service_role_policy ON entitlements
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);

-- Updated_at trigger
CREATE TRIGGER entitlements_updated_at
  BEFORE UPDATE ON entitlements
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
