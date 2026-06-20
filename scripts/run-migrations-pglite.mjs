#!/usr/bin/env node
/**
 * SYNW-004 Migration & Test Runner (PGlite)
 *
 * Executes all Supabase migrations and P0 tests against @electric-sql/pglite
 * (real PostgreSQL engine in WASM — not a mock or simulator).
 *
 * This provides execution evidence for AC1 without requiring Docker/Supabase.
 *
 * Usage: node scripts/run-migrations-pglite.mjs
 */

import { readdir, readFile } from 'node:fs/promises';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { PGlite } from '@electric-sql/pglite';

const __dirname = dirname(fileURLToPath(import.meta.url));
const worktreeRoot = join(__dirname, '..');

const migrationsDir = join(worktreeRoot, 'supabase', 'migrations');
const testsDir = join(worktreeRoot, 'supabase', 'tests', 'p0');

const MIGRATIONS = [
  '001_create_enums.sql',
  '002_create_plans.sql',
  '003_create_plan_features.sql',
  '004_create_users.sql',
  '005_create_subscriptions.sql',
  '006_create_trials.sql',
  '007_create_devices.sql',
  '008_create_entitlements.sql',
  '009_create_feature_flags.sql',
  '010_create_entitlements_view.sql',
  '011_seed_plans.sql',
];

const P0_TESTS = [
  'tc01_migration_execution.sql',
  'tc02_enum_types.sql',
  'tc03_column_validation.sql',
  'tc04_fk_constraints.sql',
  'tc05_unique_constraints.sql',
  'tc06_seed_plans.sql',
  'tc07_seed_plan_features.sql',
  'tc08_seed_feature_flags.sql',
  'tc09_rls_enabled.sql',
  'tc10_rls_isolation.sql',
  'tc14_entitlements_view.sql',
  'tc16_trial_defaults.sql',
  'tc17_enum_enforcement.sql',
  'tc21_users_auth_trigger.sql',
];

// Mock auth schema to simulate Supabase's auth.users table and roles
const MOCK_AUTH_SCHEMA = `
-- Create Supabase roles (PGlite does not have them by default)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    CREATE ROLE anon NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    CREATE ROLE authenticated NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN
    CREATE ROLE service_role NOLOGIN BYPASSRLS;
  END IF;
END $$;

CREATE SCHEMA IF NOT EXISTS auth;

CREATE TABLE auth.users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL,
  encrypted_password TEXT,
  aud TEXT DEFAULT 'authenticated',
  role TEXT DEFAULT 'authenticated',
  email_confirmed_at TIMESTAMPTZ,
  instance_id UUID,
  raw_user_meta_data JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION auth.uid()
RETURNS UUID LANGUAGE SQL STABLE AS $$
  SELECT NULL::UUID;
$$;

CREATE OR REPLACE FUNCTION auth.role()
RETURNS TEXT LANGUAGE SQL STABLE AS $$
  SELECT NULL::TEXT;
$$;
`;

async function main() {
  console.log('=== SYNW-004 Migration & Test Runner (PGlite) ===\n');

  const db = new PGlite();

  try {
    // Setup mock auth schema
    console.log('--- Setting up mock auth schema ---');
    await db.exec(MOCK_AUTH_SCHEMA);
    console.log('[PASS] auth schema created (auth.users, auth.role(), auth.uid())\n');

    // Run migrations
    console.log('--- Running 11 migrations ---');
    let migrationsPassed = 0;
    for (const migrationFile of MIGRATIONS) {
      try {
        const sql = await readFile(join(migrationsDir, migrationFile), 'utf-8');
        await db.exec(sql);
        console.log(`[PASS] ${migrationFile}`);
        migrationsPassed++;
      } catch (err) {
        console.error(`[FAIL] ${migrationFile}: ${err.message}`);
        throw err;
      }
    }
    console.log(`\n[ALL MIGRATIONS PASSED] ${migrationsPassed}/${MIGRATIONS.length} migrations executed cleanly\n`);

    // Run P0 tests
    console.log('--- Running P0 Tests ---');
    let testsPassed = 0;
    let testsFailed = 0;

    for (const testFile of P0_TESTS) {
      try {
        const sql = await readFile(join(testsDir, testFile), 'utf-8');
        const result = await db.query(sql);
        // DO blocks return NOTICE messages on success
        // PGlite doesn't throw on success
        console.log(`[PASS] ${testFile}`);
        testsPassed++;
      } catch (err) {
        console.error(`[FAIL] ${testFile}: ${err.message}`);
        testsFailed++;
      }
    }

    // Results
    console.log('\n=== RESULTS ===');
    console.log(`Migrations: ${migrationsPassed}/${MIGRATIONS.length} PASSED`);
    console.log(`P0 Tests: ${testsPassed}/${P0_TESTS.length} PASSED, ${testsFailed} FAILED`);

    if (testsFailed === 0) {
      console.log('\n*** ALL TESTS PASSED ***');
      process.exit(0);
    } else {
      console.error(`\n*** ${testsFailed} TEST(S) FAILED ***`);
      process.exit(1);
    }
  } finally {
    await db.close();
  }
}

main().catch((err) => {
  console.error('Fatal error:', err);
  process.exit(1);
});
