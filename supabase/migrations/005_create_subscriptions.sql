-- 005_create_subscriptions.sql
-- Subscriptions table: user subscription state with Paddle integration fields.

CREATE TABLE subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  plan_id UUID NOT NULL REFERENCES plans(id),
  status subscription_status NOT NULL DEFAULT 'active',
  current_period_start TIMESTAMPTZ,
  current_period_end TIMESTAMPTZ,
  cancel_at_period_end BOOLEAN NOT NULL DEFAULT FALSE,
  paddle_subscription_id TEXT,
  paddle_customer_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Partial unique index: only one active subscription per user
CREATE UNIQUE INDEX idx_subscriptions_user_active
  ON subscriptions (user_id)
  WHERE status = 'active';

-- Enable RLS: users can only read/write own rows
ALTER TABLE subscriptions ENABLE ROW LEVEL SECURITY;

CREATE POLICY subscriptions_select_own_policy ON subscriptions
  FOR SELECT TO authenticated USING (user_id = auth.uid());

CREATE POLICY subscriptions_service_role_policy ON subscriptions
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);

-- Updated_at trigger
CREATE TRIGGER subscriptions_updated_at
  BEFORE UPDATE ON subscriptions
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
