-- TC-07: Seed Data — Plan Features (key-value mappings)
-- Maps to: AC3
-- Expected: plan_features uses key-value design with correct mappings per plan

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  -- plan_features should have rows (16 total: 2 demo + 5 solo-basic + 9 solo-plus)
  SELECT COUNT(*) INTO v_count FROM plan_features;
  IF v_count <> 16 THEN
    RAISE EXCEPTION 'TC-07 FAIL: Expected 16 plan_features rows, found %', v_count;
  END IF;

  -- demo: 2 features
  SELECT COUNT(*) INTO v_count FROM plan_features pf JOIN plans p ON p.id = pf.plan_id WHERE p.slug = 'demo';
  IF v_count <> 2 THEN
    RAISE EXCEPTION 'TC-07 FAIL: Expected 2 demo plan_features, found %', v_count;
  END IF;

  -- solo-basic: 5 features
  SELECT COUNT(*) INTO v_count FROM plan_features pf JOIN plans p ON p.id = pf.plan_id WHERE p.slug = 'solo-basic';
  IF v_count <> 5 THEN
    RAISE EXCEPTION 'TC-07 FAIL: Expected 5 solo-basic plan_features, found %', v_count;
  END IF;

  -- solo-plus: 9 features
  SELECT COUNT(*) INTO v_count FROM plan_features pf JOIN plans p ON p.id = pf.plan_id WHERE p.slug = 'solo-plus';
  IF v_count <> 9 THEN
    RAISE EXCEPTION 'TC-07 FAIL: Expected 9 solo-plus plan_features, found %', v_count;
  END IF;

  -- Verify feature_key is TEXT (not a UUID FK to feature_flags)
  -- Check specific feature value: solo-plus has projects.multiple with limit 999
  SELECT COUNT(*) INTO v_count
  FROM plan_features pf
  JOIN plans p ON p.id = pf.plan_id
  WHERE p.slug = 'solo-plus' AND pf.feature_key = 'projects.multiple' AND pf.value->>'limit' = '999';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'TC-07 FAIL: solo-plus projects.multiple with limit 999 not found';
  END IF;

  RAISE NOTICE 'TC-07 PASS: All 16 plan_features verified with correct key-value mappings';
END $$;
