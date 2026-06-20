-- TC-01: Migration Execution — Verify all 8 tables + 1 view exist
-- Maps to: AC1 (all migrations run cleanly)
-- Expected: all expected tables and view exist in public schema

DO $$
DECLARE
  v_count INTEGER;
  v_expected_tables TEXT[] := ARRAY['users','plans','plan_features','subscriptions','trials','devices','entitlements','feature_flags'];
  v_table TEXT;
  v_missing TEXT;
BEGIN
  -- Check all 8 tables exist
  FOREACH v_table IN ARRAY v_expected_tables LOOP
    SELECT COUNT(*) INTO v_count FROM pg_tables WHERE schemaname = 'public' AND tablename = v_table;
    IF v_count = 0 THEN
      v_missing := COALESCE(v_missing || ', ', '') || v_table;
    END IF;
  END LOOP;

  IF v_missing IS NOT NULL THEN
    RAISE EXCEPTION 'TC-01 FAIL: Missing tables: %', v_missing;
  END IF;

  -- Check entitlements_vw view exists
  SELECT COUNT(*) INTO v_count FROM pg_views WHERE schemaname = 'public' AND viewname = 'entitlements_vw';
  IF v_count = 0 THEN
    RAISE EXCEPTION 'TC-01 FAIL: entitlements_vw view does not exist';
  END IF;

  RAISE NOTICE 'TC-01 PASS: All 8 tables + 1 view exist';
END $$;
