-- TC-21: Users Table — Auth Sync Trigger
-- Maps to: AC6
-- Expected: handle_new_user() SECURITY DEFINER trigger auto-creates users row

DO $$
DECLARE
  v_count INTEGER;
  v_user_uuid UUID := gen_random_uuid();
  v_email TEXT := 'tc21-trigger-test@test.com';
BEGIN
  -- Verify trigger exists
  SELECT COUNT(*) INTO v_count
  FROM information_schema.triggers
  WHERE event_object_table = 'users' AND event_object_schema = 'auth'
    AND trigger_name = 'on_auth_user_created';
  -- Note: trigger is on auth.users, so check differently
  SELECT COUNT(*) INTO v_count
  FROM pg_trigger
  WHERE tgname = 'on_auth_user_created';
  IF v_count = 0 THEN
    RAISE EXCEPTION 'TC-21 FAIL: on_auth_user_created trigger not found';
  END IF;

  -- Verify function exists
  SELECT COUNT(*) INTO v_count FROM information_schema.routines
  WHERE routine_name = 'handle_new_user' AND routine_schema = 'public';
  IF v_count = 0 THEN
    RAISE EXCEPTION 'TC-21 FAIL: handle_new_user function not found';
  END IF;

  -- Insert into auth.users and verify trigger fires
  INSERT INTO auth.users (id, email, encrypted_password, aud, role, email_confirmed_at, instance_id, raw_user_meta_data)
  VALUES (v_user_uuid, v_email, 'dummy', 'authenticated', 'authenticated', NOW(), '00000000-0000-0000-0000-000000000000', '{"display_name": "Test User"}'::jsonb);

  -- Verify public.users row was auto-created
  SELECT COUNT(*) INTO v_count FROM public.users WHERE id = v_user_uuid;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'TC-21 FAIL: users row not auto-created by trigger (count=%)', v_count;
  END IF;

  -- Verify email was synced
  SELECT COUNT(*) INTO v_count FROM public.users WHERE id = v_user_uuid AND email = v_email;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'TC-21 FAIL: email not synced to users table';
  END IF;

  -- Verify display_name from raw_user_meta_data
  SELECT COUNT(*) INTO v_count FROM public.users WHERE id = v_user_uuid AND display_name = 'Test User';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'TC-21 FAIL: display_name not extracted from raw_user_meta_data';
  END IF;

  RAISE NOTICE 'TC-21 PASS: Auth sync trigger verified — users row auto-created with email and display_name';
END $$;
