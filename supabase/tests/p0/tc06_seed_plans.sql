-- TC-06: Seed Data — Plans (exactly 3 plans with correct values)
-- Maps to: AC3
-- Expected: 3 plans with exact canonical values from story

DO $$
DECLARE
  v_count INTEGER;
  v_slug TEXT;
  v_name TEXT;
  v_monthly INTEGER;
  v_annual INTEGER;
  v_trial INTEGER;
  v_device INTEGER;
  v_active BOOLEAN;
BEGIN
  -- Exactly 3 plans
  SELECT COUNT(*) INTO v_count FROM plans;
  IF v_count <> 3 THEN
    RAISE EXCEPTION 'TC-06 FAIL: Expected 3 plans, found %', v_count;
  END IF;

  -- demo plan
  SELECT slug, name, monthly_price_cents, annual_price_cents, trial_days, device_limit, is_active
  INTO v_slug, v_name, v_monthly, v_annual, v_trial, v_device, v_active
  FROM plans WHERE slug = 'demo';
  IF v_slug IS NULL THEN RAISE EXCEPTION 'TC-06 FAIL: demo plan not found'; END IF;
  IF v_monthly <> 0 OR v_annual <> 0 OR v_trial <> 0 OR v_device <> 1 OR v_active <> true THEN
    RAISE EXCEPTION 'TC-06 FAIL: demo plan values incorrect (monthly=%, annual=%, trial=%, device=%, active=%)', v_monthly, v_annual, v_trial, v_device, v_active;
  END IF;

  -- solo-basic plan
  SELECT slug, name, monthly_price_cents, annual_price_cents, trial_days, device_limit, is_active
  INTO v_slug, v_name, v_monthly, v_annual, v_trial, v_device, v_active
  FROM plans WHERE slug = 'solo-basic';
  IF v_slug IS NULL THEN RAISE EXCEPTION 'TC-06 FAIL: solo-basic plan not found'; END IF;
  IF v_name <> 'Solo Basic' OR v_monthly <> 999 OR v_annual <> 9990 OR v_trial <> 14 OR v_device <> 1 OR v_active <> true THEN
    RAISE EXCEPTION 'TC-06 FAIL: solo-basic plan values incorrect';
  END IF;

  -- solo-plus plan
  SELECT slug, name, monthly_price_cents, annual_price_cents, trial_days, device_limit, is_active
  INTO v_slug, v_name, v_monthly, v_annual, v_trial, v_device, v_active
  FROM plans WHERE slug = 'solo-plus';
  IF v_slug IS NULL THEN RAISE EXCEPTION 'TC-06 FAIL: solo-plus plan not found'; END IF;
  IF v_name <> 'Solo Plus' OR v_monthly <> 1999 OR v_annual <> 19990 OR v_trial <> 14 OR v_device <> 3 OR v_active <> true THEN
    RAISE EXCEPTION 'TC-06 FAIL: solo-plus plan values incorrect';
  END IF;

  RAISE NOTICE 'TC-06 PASS: All 3 seed plans verified with correct values';
END $$;
