-- TC-08: Seed Data — Feature Flags
-- Maps to: AC3
-- Expected: feature flags with correct schema and values

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  -- Exactly 10 feature flags
  SELECT COUNT(*) INTO v_count FROM feature_flags;
  IF v_count <> 10 THEN
    RAISE EXCEPTION 'TC-08 FAIL: Expected 10 feature_flags, found %', v_count;
  END IF;

  -- Verify all are active
  SELECT COUNT(*) INTO v_count FROM feature_flags WHERE is_active = true;
  IF v_count <> 10 THEN
    RAISE EXCEPTION 'TC-08 FAIL: Not all feature_flags are active';
  END IF;

  -- Verify specific flags exist
  SELECT COUNT(*) INTO v_count FROM feature_flags WHERE key = 'desktop.core';
  IF v_count <> 1 THEN RAISE EXCEPTION 'TC-08 FAIL: desktop.core flag missing'; END IF;

  SELECT COUNT(*) INTO v_count FROM feature_flags WHERE key = 'remote_control';
  IF v_count <> 1 THEN RAISE EXCEPTION 'TC-08 FAIL: remote_control flag missing'; END IF;

  -- Verify value is JSONB
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'feature_flags' AND column_name = 'value' AND data_type = 'jsonb' AND is_nullable = 'NO';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-08 FAIL: feature_flags.value is not JSONB NOT NULL'; END IF;

  RAISE NOTICE 'TC-08 PASS: All 10 feature flags verified';
END $$;
