-- TC-05: Schema — Unique Constraints
-- Maps to: AC2
-- Expected: unique constraints present and enforced

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  -- plans.slug UNIQUE
  SELECT COUNT(*) INTO v_count FROM pg_indexes
  WHERE schemaname = 'public' AND tablename = 'plans'
    AND indexdef LIKE '%UNIQUE%' AND indexdef LIKE '%slug%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-05 FAIL: plans.slug UNIQUE constraint missing'; END IF;

  -- feature_flags.key UNIQUE
  SELECT COUNT(*) INTO v_count FROM pg_indexes
  WHERE schemaname = 'public' AND tablename = 'feature_flags'
    AND indexdef LIKE '%UNIQUE%' AND indexdef LIKE '%key%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-05 FAIL: feature_flags.key UNIQUE constraint missing'; END IF;

  -- plan_features UNIQUE(plan_id, feature_key)
  SELECT COUNT(*) INTO v_count FROM pg_indexes
  WHERE schemaname = 'public' AND tablename = 'plan_features'
    AND indexdef LIKE '%UNIQUE%' AND indexdef LIKE '%plan_id%' AND indexdef LIKE '%feature_key%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-05 FAIL: plan_features UNIQUE(plan_id, feature_key) missing'; END IF;

  -- entitlements UNIQUE(user_id, feature_key)
  SELECT COUNT(*) INTO v_count FROM pg_indexes
  WHERE schemaname = 'public' AND tablename = 'entitlements'
    AND indexdef LIKE '%UNIQUE%' AND indexdef LIKE '%user_id%' AND indexdef LIKE '%feature_key%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-05 FAIL: entitlements UNIQUE(user_id, feature_key) missing'; END IF;

  -- subscriptions partial unique index on (user_id) WHERE status = 'active'
  SELECT COUNT(*) INTO v_count FROM pg_indexes
  WHERE schemaname = 'public' AND tablename = 'subscriptions'
    AND indexdef LIKE '%UNIQUE%' AND indexdef LIKE '%user_id%' AND indexdef LIKE '%active%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-05 FAIL: subscriptions partial unique on user_id WHERE active missing'; END IF;

  -- devices partial unique on (user_id, device_fingerprint) WHERE is_active AND fingerprint NOT NULL
  SELECT COUNT(*) INTO v_count FROM pg_indexes
  WHERE schemaname = 'public' AND tablename = 'devices'
    AND indexdef LIKE '%UNIQUE%' AND indexdef LIKE '%device_fingerprint%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-05 FAIL: devices fingerprint unique constraint missing'; END IF;

  RAISE NOTICE 'TC-05 PASS: All unique constraints verified';
END $$;
