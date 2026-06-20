-- TC-14: Entitlements View — Correct Feature Mapping
-- Maps to: AC4, Risk R6
-- Expected: entitlements_vw view exists with correct filter logic

DO $$
DECLARE
  v_count INTEGER;
  v_user_uuid UUID := gen_random_uuid();
BEGIN
  -- Verify view exists
  SELECT COUNT(*) INTO v_count FROM pg_views WHERE schemaname = 'public' AND viewname = 'entitlements_vw';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-14 FAIL: entitlements_vw view does not exist'; END IF;

  -- Insert a test user into auth.users (for FK)
  INSERT INTO auth.users (id, email, encrypted_password, aud, role, email_confirmed_at, instance_id)
  VALUES (v_user_uuid, 'tc14-test@test.com', 'dummy', 'authenticated', 'authenticated', NOW(), '00000000-0000-0000-0000-000000000000');

  -- Insert active entitlement
  INSERT INTO entitlements (user_id, source_type, source_id, feature_key, value, expires_at)
  VALUES (v_user_uuid, 'manual', NULL, 'test.feature', '{"enabled": true}'::jsonb, NULL);

  -- Verify active entitlement appears in view
  SELECT COUNT(*) INTO v_count FROM entitlements_vw WHERE user_id = v_user_uuid AND feature_key = 'test.feature';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'TC-14 FAIL: active entitlement not found in view (count=%)', v_count;
  END IF;

  -- Insert revoked entitlement (should NOT appear in view)
  INSERT INTO entitlements (user_id, source_type, feature_key, value, revoked_at)
  VALUES (v_user_uuid, 'manual', 'revoked.feature', '{"enabled": true}'::jsonb, NOW());

  SELECT COUNT(*) INTO v_count FROM entitlements_vw WHERE user_id = v_user_uuid AND feature_key = 'revoked.feature';
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'TC-14 FAIL: revoked entitlement should not appear in view';
  END IF;

  -- Insert expired entitlement (should NOT appear in view)
  INSERT INTO entitlements (user_id, source_type, feature_key, value, expires_at)
  VALUES (v_user_uuid, 'manual', 'expired.feature', '{"enabled": true}'::jsonb, NOW() - INTERVAL '1 day');

  SELECT COUNT(*) INTO v_count FROM entitlements_vw WHERE user_id = v_user_uuid AND feature_key = 'expired.feature';
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'TC-14 FAIL: expired entitlement should not appear in view';
  END IF;

  RAISE NOTICE 'TC-14 PASS: entitlements_vw correctly filters revoked and expired entitlements';
END $$;
