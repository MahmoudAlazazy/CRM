-- The platform console lists each company's subscription and headcount.
-- Read-only windows: every write still runs with app.tenant_id set to the target.
CREATE POLICY platform_read ON "subscriptions"
  FOR SELECT USING (current_setting('app.is_platform', true) = 'true');

CREATE POLICY platform_read ON "memberships"
  FOR SELECT USING (current_setting('app.is_platform', true) = 'true');
