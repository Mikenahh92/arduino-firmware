-- 010_create_entitlements_view.sql
-- entitlements_vw: computed view for runtime entitlement lookups.
-- Filters out revoked and expired entitlements.

CREATE VIEW entitlements_vw AS
SELECT
  e.user_id,
  e.feature_key,
  e.value AS effective_value,
  e.source_type AS source,
  e.expires_at,
  e.granted_at
FROM entitlements e
WHERE e.revoked_at IS NULL
  AND (e.expires_at IS NULL OR e.expires_at > NOW());
