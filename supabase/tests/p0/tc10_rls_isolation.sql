-- TC-10: RLS — Subscription Isolation (policy existence)
-- Maps to: AC2, Risk R1
-- Expected: RLS policies enforce user-scoped access for user-owned tables

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  -- subscriptions: SELECT policy with user_id = auth.uid()
  SELECT COUNT(*) INTO v_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'subscriptions'
    AND cmd = 'SELECT' AND qual LIKE '%auth.uid()%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-10 FAIL: subscriptions SELECT RLS policy missing or wrong'; END IF;

  -- trials: SELECT policy with user_id = auth.uid()
  SELECT COUNT(*) INTO v_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'trials'
    AND cmd = 'SELECT' AND qual LIKE '%auth.uid()%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-10 FAIL: trials SELECT RLS policy missing or wrong'; END IF;

  -- devices: SELECT policy with user_id = auth.uid()
  SELECT COUNT(*) INTO v_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'devices'
    AND cmd = 'SELECT' AND qual LIKE '%auth.uid()%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-10 FAIL: devices SELECT RLS policy missing or wrong'; END IF;

  -- entitlements: SELECT policy with user_id = auth.uid()
  SELECT COUNT(*) INTO v_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'entitlements'
    AND cmd = 'SELECT' AND qual LIKE '%auth.uid()%';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-10 FAIL: entitlements SELECT RLS policy missing or wrong'; END IF;

  -- plans: SELECT policy (public read)
  SELECT COUNT(*) INTO v_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'plans' AND cmd = 'SELECT';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-10 FAIL: plans SELECT (public read) policy missing'; END IF;

  -- feature_flags: SELECT policy (public read)
  SELECT COUNT(*) INTO v_count
  FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'feature_flags' AND cmd = 'SELECT';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-10 FAIL: feature_flags SELECT (public read) policy missing'; END IF;

  RAISE NOTICE 'TC-10 PASS: All RLS isolation policies verified';
END $$;
