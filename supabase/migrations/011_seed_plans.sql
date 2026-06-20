-- 011_seed_plans.sql
-- Seed data for Phase 1 plans, plan_features, and feature_flags.
-- Canonical seed data from story (source of truth).

-- ============================================================
-- Plans: 3 plans (demo, solo-basic, solo-plus)
-- ============================================================

INSERT INTO plans (slug, name, description, monthly_price_cents, annual_price_cents, trial_days, device_limit, is_active)
VALUES
  ('demo', 'Demo', 'Free demo plan with limited features', 0, 0, 0, 1, true),
  ('solo-basic', 'Solo Basic', 'Basic plan for individual developers', 999, 9990, 14, 1, true),
  ('solo-plus', 'Solo Plus', 'Premium plan with advanced features', 1999, 19990, 14, 3, true);

-- ============================================================
-- Plan Features: key-value mappings per plan
-- ============================================================

-- demo features
INSERT INTO plan_features (plan_id, feature_key, value)
VALUES
  ((SELECT id FROM plans WHERE slug = 'demo'), 'desktop.core', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'demo'), 'projects.single', '{"enabled": true}'::jsonb);

-- solo-basic features
INSERT INTO plan_features (plan_id, feature_key, value)
VALUES
  ((SELECT id FROM plans WHERE slug = 'solo-basic'), 'desktop.core', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-basic'), 'projects.multiple', '{"limit": 5}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-basic'), 'import', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-basic'), 'export', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-basic'), 'integrations', '{"enabled": true}'::jsonb);

-- solo-plus features
INSERT INTO plan_features (plan_id, feature_key, value)
VALUES
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'desktop.core', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'projects.multiple', '{"limit": 999}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'import', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'export', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'integrations', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'auto_mode', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'gateway', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'repos.multiple', '{"enabled": true}'::jsonb),
  ((SELECT id FROM plans WHERE slug = 'solo-plus'), 'remote_control', '{"enabled": true}'::jsonb);

-- ============================================================
-- Feature Flags: global feature toggles
-- ============================================================

INSERT INTO feature_flags (key, description, value, is_active)
VALUES
  ('desktop.core', 'Desktop Core', '{"enabled": true}'::jsonb, true),
  ('projects.single', 'Single Project', '{"enabled": true}'::jsonb, true),
  ('projects.multiple', 'Multiple Projects', '{"limit": 1}'::jsonb, true),
  ('import', 'Import Projects', '{"enabled": true}'::jsonb, true),
  ('export', 'Export Projects', '{"enabled": true}'::jsonb, true),
  ('auto_mode', 'Auto Mode', '{"enabled": true}'::jsonb, true),
  ('gateway', 'Gateway App', '{"enabled": true}'::jsonb, true),
  ('integrations', 'Integrations', '{"enabled": true}'::jsonb, true),
  ('repos.multiple', 'Multi-Repo Support', '{"enabled": true}'::jsonb, true),
  ('remote_control', 'Remote Runtime Control', '{"enabled": true}'::jsonb, true);
