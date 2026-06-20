-- 001_create_enums.sql
-- Create PostgreSQL ENUM types for Phase 1 data model.
-- Only 3 ENUMs defined by the story — no additional ENUMs.

-- Subscription lifecycle status
CREATE TYPE subscription_status AS ENUM (
  'active',
  'past_due',
  'canceled',
  'expired',
  'trialing'
);

-- Trial lifecycle status
CREATE TYPE trial_status AS ENUM (
  'active',
  'converted',
  'expired'
);

-- Entitlement source origin
CREATE TYPE entitlement_source AS ENUM (
  'plan',
  'trial',
  'promotion',
  'manual'
);
