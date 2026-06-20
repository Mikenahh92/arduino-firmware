-- TC-09: RLS — Enabled on User-Scoped Tables
-- Maps to: AC2
-- Expected: RLS enabled on all user-scoped tables

DO $$
DECLARE
  v_count INTEGER;
  v_table TEXT;
  v_expected_tables TEXT[] := ARRAY['users','plans','plan_features','subscriptions','trials','devices','entitlements','feature_flags'];
BEGIN
  FOREACH v_table IN ARRAY v_expected_tables LOOP
    SELECT COUNT(*) INTO v_count FROM pg_tables WHERE schemaname = 'public' AND tablename = v_table AND rowsecurity = true;
    IF v_count = 0 THEN
      RAISE EXCEPTION 'TC-09 FAIL: RLS not enabled on table: %', v_table;
    END IF;
  END LOOP;

  RAISE NOTICE 'TC-09 PASS: RLS enabled on all 8 tables';
END $$;
