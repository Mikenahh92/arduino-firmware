-- TC-02: Schema — ENUM Types
-- Maps to: AC5 (ENUMs enforce valid status values)
-- Expected: 3 ENUM types with correct values

DO $$
DECLARE
  v_count INTEGER;
  v_values TEXT[];
BEGIN
  -- subscription_status
  SELECT array_agg(enumlabel ORDER BY enumsortorder) INTO v_values
  FROM pg_enum WHERE enumtypid = (SELECT oid FROM pg_type WHERE typname = 'subscription_status');
  IF v_values IS NULL OR array_length(v_values, 1) <> 5 THEN
    RAISE EXCEPTION 'TC-02 FAIL: subscription_status has wrong number of values';
  END IF;
  IF NOT (v_values[1] = 'active' AND v_values[2] = 'past_due' AND v_values[3] = 'canceled' AND v_values[4] = 'expired' AND v_values[5] = 'trialing') THEN
    RAISE EXCEPTION 'TC-02 FAIL: subscription_status values incorrect';
  END IF;

  -- trial_status
  SELECT array_agg(enumlabel ORDER BY enumsortorder) INTO v_values
  FROM pg_enum WHERE enumtypid = (SELECT oid FROM pg_type WHERE typname = 'trial_status');
  IF v_values IS NULL OR array_length(v_values, 1) <> 3 THEN
    RAISE EXCEPTION 'TC-02 FAIL: trial_status has wrong number of values';
  END IF;
  IF NOT (v_values[1] = 'active' AND v_values[2] = 'converted' AND v_values[3] = 'expired') THEN
    RAISE EXCEPTION 'TC-02 FAIL: trial_status values incorrect';
  END IF;

  -- entitlement_source
  SELECT array_agg(enumlabel ORDER BY enumsortorder) INTO v_values
  FROM pg_enum WHERE enumtypid = (SELECT oid FROM pg_type WHERE typname = 'entitlement_source');
  IF v_values IS NULL OR array_length(v_values, 1) <> 4 THEN
    RAISE EXCEPTION 'TC-02 FAIL: entitlement_source has wrong number of values';
  END IF;
  IF NOT (v_values[1] = 'plan' AND v_values[2] = 'trial' AND v_values[3] = 'promotion' AND v_values[4] = 'manual') THEN
    RAISE EXCEPTION 'TC-02 FAIL: entitlement_source values incorrect';
  END IF;

  -- Verify exactly 3 ENUMs exist in public schema
  SELECT COUNT(*) INTO v_count
  FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
  WHERE n.nspname = 'public' AND t.typtype = 'e';
  IF v_count <> 3 THEN
    RAISE EXCEPTION 'TC-02 FAIL: Expected 3 ENUMs, found %', v_count;
  END IF;

  RAISE NOTICE 'TC-02 PASS: All 3 ENUM types verified with correct values';
END $$;
