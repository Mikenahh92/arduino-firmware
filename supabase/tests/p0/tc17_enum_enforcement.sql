-- TC-17: ENUM Value Enforcement
-- Maps to: AC5
-- Expected: ENUMs enforce valid values; invalid values rejected

DO $$
DECLARE
  v_user_uuid UUID := gen_random_uuid();
  v_plan_id UUID;
BEGIN
  -- Setup test user
  INSERT INTO auth.users (id, email, encrypted_password, aud, role, email_confirmed_at, instance_id)
  VALUES (v_user_uuid, 'tc17-test@test.com', 'dummy', 'authenticated', 'authenticated', NOW(), '00000000-0000-0000-0000-000000000000');

  SELECT id INTO v_plan_id FROM plans WHERE slug = 'demo';

  -- Valid subscription status
  INSERT INTO subscriptions (user_id, plan_id, status)
  VALUES (v_user_uuid, v_plan_id, 'active');

  -- Invalid subscription status should fail
  BEGIN
    INSERT INTO subscriptions (user_id, plan_id, status)
    VALUES (v_user_uuid, v_plan_id, 'invalid_status');
    RAISE EXCEPTION 'TC-17 FAIL: invalid subscription status was accepted';
  EXCEPTION WHEN invalid_text_representation THEN
    -- Expected
  END;

  -- Valid trial status
  INSERT INTO trials (user_id, plan_id, expires_at, status)
  VALUES (v_user_uuid, v_plan_id, NOW() + INTERVAL '14 days', 'active');

  -- Invalid trial status should fail
  BEGIN
    INSERT INTO trials (user_id, plan_id, expires_at, status)
    VALUES (v_user_uuid, v_plan_id, NOW() + INTERVAL '14 days', 'bogus');
    RAISE EXCEPTION 'TC-17 FAIL: invalid trial status was accepted';
  EXCEPTION WHEN invalid_text_representation THEN
    -- Expected
  END;

  -- entitlements.source_type is TEXT (not ENUM), should accept any string
  INSERT INTO entitlements (user_id, source_type, feature_key, value)
  VALUES (v_user_uuid, 'plan', 'test.feature', '{"enabled": true}'::jsonb);

  RAISE NOTICE 'TC-17 PASS: ENUM enforcement verified (valid values accepted, invalid rejected)';
END $$;
