-- Separate audit administration from the application role.
REVOKE TRUNCATE ON audit_events FROM PUBLIC, ssp_app;
REVOKE EXECUTE ON FUNCTION prune_audit_events(timestamptz) FROM ssp_app;
GRANT EXECUTE ON FUNCTION prune_audit_events(timestamptz) TO CURRENT_USER;
