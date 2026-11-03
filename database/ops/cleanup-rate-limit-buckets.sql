-- Run from a scheduled maintenance task; only expired buckets older than 24h are removed.
DELETE FROM rc2.web_login_rate_limits
WHERE updated_at < now() - interval '24 hours'
  AND (blocked_until IS NULL OR blocked_until < now());

DELETE FROM rc2.web_api_rate_limits
WHERE updated_at < now() - interval '24 hours'
  AND (blocked_until IS NULL OR blocked_until < now());
