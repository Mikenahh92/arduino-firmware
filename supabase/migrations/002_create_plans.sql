-- 002_create_plans.sql
-- Plans table: subscription plans (demo, solo-basic, solo-plus).
-- Column names aligned to story: slug, name, monthly_price_cents, annual_price_cents, etc.

-- Updated_at helper function (used by triggers on multiple tables)
CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  description TEXT,
  monthly_price_cents INTEGER,          -- NULL for free plan
  annual_price_cents INTEGER,           -- NULL for free plan
  trial_days INTEGER DEFAULT 14,
  device_limit INTEGER NOT NULL DEFAULT 1,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable RLS: public read, service_role write
ALTER TABLE plans ENABLE ROW LEVEL SECURITY;

CREATE POLICY plans_select_policy ON plans
  FOR SELECT TO anon, authenticated USING (TRUE);

CREATE POLICY plans_service_role_policy ON plans
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);

-- Updated_at trigger
CREATE TRIGGER plans_updated_at
  BEFORE UPDATE ON plans
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
