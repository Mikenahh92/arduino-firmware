-- 006_create_trials.sql
-- Trials table: user trial periods with plan reference.

CREATE TABLE trials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  plan_id UUID NOT NULL REFERENCES plans(id),
  status trial_status NOT NULL DEFAULT 'active',
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expires_at TIMESTAMPTZ NOT NULL,
  converted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index: active trials by user
CREATE INDEX idx_trials_user_active
  ON trials (user_id)
  WHERE status = 'active';

-- Index: expiry sweep for active trials
CREATE INDEX idx_trials_expires
  ON trials (expires_at)
  WHERE status = 'active';

-- Enable RLS: users can only read/write own rows
ALTER TABLE trials ENABLE ROW LEVEL SECURITY;

CREATE POLICY trials_select_own_policy ON trials
  FOR SELECT TO authenticated USING (user_id = auth.uid());

CREATE POLICY trials_service_role_policy ON trials
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);
