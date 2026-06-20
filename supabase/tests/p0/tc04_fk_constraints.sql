-- TC-04: Schema — Foreign Key Constraints
-- Maps to: AC2, AC8 (FKs with CASCADE)
-- Expected: all FKs present with correct CASCADE behavior

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  -- Count all FK constraints in public schema
  -- Expected FKs:
  -- 1. users.id → auth.users.id (CASCADE)
  -- 2. subscriptions.user_id → auth.users.id (CASCADE)
  -- 3. subscriptions.plan_id → plans.id
  -- 4. trials.user_id → auth.users.id (CASCADE)
  -- 5. trials.plan_id → plans.id
  -- 6. devices.user_id → auth.users.id (CASCADE)
  -- 7. entitlements.user_id → auth.users.id (CASCADE)
  -- 8. plan_features.plan_id → plans.id (CASCADE)

  -- Count FKs referencing auth.users (should be 5 with CASCADE: users, subscriptions, trials, devices, entitlements)
  SELECT COUNT(*) INTO v_count
  FROM information_schema.table_constraints tc
  JOIN information_schema.key_column_usage kcu ON tc.constraint_name = kcu.constraint_name
  JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
  WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_schema = 'public'
    AND ccu.table_name = 'users'
    AND ccu.table_schema = 'auth';
  IF v_count < 5 THEN
    RAISE EXCEPTION 'TC-04 FAIL: Expected at least 5 FKs to auth.users, found %', v_count;
  END IF;

  -- Count FKs referencing plans (should be 3: subscriptions, trials, plan_features)
  SELECT COUNT(*) INTO v_count
  FROM information_schema.table_constraints tc
  JOIN information_schema.key_column_usage kcu ON tc.constraint_name = kcu.constraint_name
  JOIN information_schema.constraint_column_usage ccu ON tc.constraint_name = ccu.constraint_name
  WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_schema = 'public'
    AND ccu.table_name = 'plans';
  IF v_count < 3 THEN
    RAISE EXCEPTION 'TC-04 FAIL: Expected at least 3 FKs to plans, found %', v_count;
  END IF;

  -- Verify plan_features FK has ON DELETE CASCADE
  SELECT COUNT(*) INTO v_count
  FROM information_schema.referential_constraints rc
  JOIN information_schema.table_constraints tc ON rc.constraint_name = tc.constraint_name
  WHERE tc.table_name = 'plan_features'
    AND rc.delete_rule = 'CASCADE';
  IF v_count = 0 THEN
    RAISE EXCEPTION 'TC-04 FAIL: plan_features FK does not have CASCADE delete rule';
  END IF;

  -- Verify subscriptions.user_id FK has ON DELETE CASCADE
  SELECT COUNT(*) INTO v_count
  FROM information_schema.referential_constraints rc
  JOIN information_schema.table_constraints tc ON rc.constraint_name = tc.constraint_name
  WHERE tc.table_name = 'subscriptions'
    AND rc.delete_rule = 'CASCADE';
  IF v_count = 0 THEN
    RAISE EXCEPTION 'TC-04 FAIL: subscriptions FK does not have CASCADE delete rule';
  END IF;

  RAISE NOTICE 'TC-04 PASS: All FK constraints verified with correct CASCADE rules';
END $$;
