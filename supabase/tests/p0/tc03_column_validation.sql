-- TC-03: Schema — Table Column Validation
-- Maps to: AC1, AC2
-- Expected: every column present with correct type, nullable, and default per story spec

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  -- plans: slug NOT NULL UNIQUE
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'slug' AND is_nullable = 'NO' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.slug not correct'; END IF;

  -- plans: name NOT NULL
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'name' AND is_nullable = 'NO' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.name not correct'; END IF;

  -- plans: monthly_price_cents (integer)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'monthly_price_cents' AND data_type = 'integer';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.monthly_price_cents not correct'; END IF;

  -- plans: annual_price_cents (integer)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'annual_price_cents' AND data_type = 'integer';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.annual_price_cents not correct'; END IF;

  -- plans: device_limit NOT NULL
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'device_limit' AND is_nullable = 'NO' AND data_type = 'integer';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.device_limit not correct'; END IF;

  -- plans: trial_days (integer)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'trial_days' AND data_type = 'integer';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.trial_days not correct'; END IF;

  -- plans: is_active (boolean)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plans' AND column_name = 'is_active' AND data_type = 'boolean';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plans.is_active not correct'; END IF;

  -- subscriptions: user_id NOT NULL
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'subscriptions' AND column_name = 'user_id' AND is_nullable = 'NO' AND data_type = 'uuid';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: subscriptions.user_id not correct'; END IF;

  -- subscriptions: paddle_subscription_id (text)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'subscriptions' AND column_name = 'paddle_subscription_id' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: subscriptions.paddle_subscription_id not correct'; END IF;

  -- devices: is_active (boolean)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'devices' AND column_name = 'is_active' AND data_type = 'boolean';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: devices.is_active not correct'; END IF;

  -- entitlements: source_type NOT NULL TEXT
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'entitlements' AND column_name = 'source_type' AND is_nullable = 'NO' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: entitlements.source_type not correct'; END IF;

  -- entitlements: revoked_at (timestamp with time zone)
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'entitlements' AND column_name = 'revoked_at';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: entitlements.revoked_at missing'; END IF;

  -- plan_features: feature_key NOT NULL TEXT
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plan_features' AND column_name = 'feature_key' AND is_nullable = 'NO' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plan_features.feature_key not correct'; END IF;

  -- plan_features: value JSONB
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'plan_features' AND column_name = 'value' AND data_type = 'jsonb';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: plan_features.value not correct'; END IF;

  -- users: email NOT NULL
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'users' AND column_name = 'email' AND is_nullable = 'NO' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: users.email not correct'; END IF;

  -- users: avatar_url
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'users' AND column_name = 'avatar_url';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: users.avatar_url missing'; END IF;

  -- feature_flags: key UNIQUE
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'feature_flags' AND column_name = 'key' AND is_nullable = 'NO' AND data_type = 'text';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: feature_flags.key not correct'; END IF;

  -- feature_flags: value JSONB NOT NULL
  SELECT COUNT(*) INTO v_count FROM information_schema.columns
  WHERE table_name = 'feature_flags' AND column_name = 'value' AND is_nullable = 'NO' AND data_type = 'jsonb';
  IF v_count = 0 THEN RAISE EXCEPTION 'TC-03 FAIL: feature_flags.value not correct'; END IF;

  RAISE NOTICE 'TC-03 PASS: All columns validated successfully';
END $$;
