-- 007_create_devices.sql
-- Devices table: user device registrations.
-- Uses is_active BOOLEAN (NOT device_status ENUM).

CREATE TABLE devices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  device_name TEXT,
  device_fingerprint TEXT,
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index: active devices for a user (device limit check)
CREATE INDEX idx_devices_user_active
  ON devices (user_id)
  WHERE is_active = TRUE;

-- Index: lookup by fingerprint (device activation)
CREATE INDEX idx_devices_fingerprint
  ON devices (device_fingerprint);

-- Partial unique index: prevents duplicate active device per user with fingerprint
CREATE UNIQUE INDEX idx_devices_user_fingerprint_active
  ON devices (user_id, device_fingerprint)
  WHERE is_active = TRUE AND device_fingerprint IS NOT NULL;

-- Enable RLS: users can only manage own devices
ALTER TABLE devices ENABLE ROW LEVEL SECURITY;

CREATE POLICY devices_select_own_policy ON devices
  FOR SELECT TO authenticated USING (user_id = auth.uid());

CREATE POLICY devices_insert_own_policy ON devices
  FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid());

CREATE POLICY devices_update_own_policy ON devices
  FOR UPDATE TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

CREATE POLICY devices_delete_own_policy ON devices
  FOR DELETE TO authenticated USING (user_id = auth.uid());

CREATE POLICY devices_service_role_policy ON devices
  FOR ALL TO service_role USING (TRUE) WITH CHECK (TRUE);
