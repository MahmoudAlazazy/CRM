-- The platform console lists every company; nothing else may read across tenants.
-- Permissive policies OR together, so this only adds a window when the flag is set,
-- and it is read-only: writes still run with app.tenant_id set to the target company.
CREATE POLICY platform_read ON "tenants"
  FOR SELECT USING (current_setting('app.is_platform', true) = 'true');
