-- The platform owner administers other companies (trial, status), so the tenant
-- registry has to accept a platform write. The setting is only ever turned on by
-- the service's platform runner, never by a request from a company.
DROP POLICY IF EXISTS tenant_isolation ON tenants;
CREATE POLICY tenant_isolation ON tenants
  USING (
    id = NULLIF(current_setting('app.tenant_id', true), '')::uuid
    OR current_setting('app.is_platform', true) = 'true'
  )
  WITH CHECK (
    id = NULLIF(current_setting('app.tenant_id', true), '')::uuid
    OR current_setting('app.is_platform', true) = 'true'
  );
