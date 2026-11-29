-- Preserve the source application policies and service access. Enable RLS on
-- every application table and keep owner-executed views server-only.
-- Original Storage policies granted unauthenticated writes and deletes, so
-- they are excluded from this development baseline.

SET LOCAL search_path = public, extensions, pg_catalog;

ALTER TABLE public.admin_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bonuses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.car_check_ins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.car_washer_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.check_in_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.check_in_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.commission_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_milestone_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_material_returns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.material_return_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_request ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_transaction_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tool_return_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.washer_loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.washer_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.washer_tools ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.worker_tools ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Super admins can manage admin profiles" ON public.admin_profiles AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Super admins can manage bonuses" ON public.bonuses AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Admins can view their location check-ins" ON public.car_check_ins AS PERMISSIVE FOR SELECT TO PUBLIC USING ((((auth.jwt() ->> 'role'::text) = 'admin'::text) AND (assigned_admin_id = auth.uid())));

CREATE POLICY "Super admins can view all check-ins" ON public.car_check_ins AS PERMISSIVE FOR SELECT TO PUBLIC USING (((auth.jwt() ->> 'role'::text) = 'super_admin'::text));

CREATE POLICY "Washers can view their assigned check-ins" ON public.car_check_ins AS PERMISSIVE FOR SELECT TO PUBLIC USING ((((auth.jwt() ->> 'role'::text) = 'car_washer'::text) AND (assigned_washer_id = auth.uid())));

CREATE POLICY "Admins can manage their assigned car washer profiles" ON public.car_washer_profiles AS PERMISSIVE FOR ALL TO PUBLIC USING (((get_user_role() = 'admin'::user_role) AND (assigned_admin_id = auth.uid())));

CREATE POLICY "Car washers can view their own profile" ON public.car_washer_profiles AS PERMISSIVE FOR SELECT TO PUBLIC USING (((get_user_role() = 'car_washer'::user_role) AND (user_id = auth.uid())));

CREATE POLICY "Super admins can manage all car washer profiles" ON public.car_washer_profiles AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Super admins can manage check-in services" ON public.check_in_services AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Admins can view customers" ON public.customers AS PERMISSIVE FOR SELECT TO PUBLIC USING (((auth.jwt() ->> 'role'::text) = 'admin'::text));

CREATE POLICY "Super admins can view all customers" ON public.customers AS PERMISSIVE FOR SELECT TO PUBLIC USING (((auth.jwt() ->> 'role'::text) = 'super_admin'::text));

CREATE POLICY "Washers can view customers" ON public.customers AS PERMISSIVE FOR SELECT TO PUBLIC USING (((auth.jwt() ->> 'role'::text) = 'car_washer'::text));

CREATE POLICY "Admins can view stock" ON public.inventory AS PERMISSIVE FOR SELECT TO PUBLIC USING (((auth.jwt() ->> 'role'::text) = 'admin'::text));

CREATE POLICY "Super admins can manage all stock" ON public.inventory AS PERMISSIVE FOR ALL TO PUBLIC USING (((auth.jwt() ->> 'role'::text) = 'super_admin'::text));

CREATE POLICY "Users can update their own notifications" ON public.notifications AS PERMISSIVE FOR UPDATE TO PUBLIC USING ((user_id = auth.uid()));

CREATE POLICY "Users can view their own notifications" ON public.notifications AS PERMISSIVE FOR SELECT TO PUBLIC USING ((user_id = auth.uid()));

CREATE POLICY "Admins can view location payments" ON public.payments AS PERMISSIVE FOR SELECT TO PUBLIC USING (((get_user_role() = 'admin'::user_role) AND (check_in_id IN ( SELECT car_check_ins.id
   FROM car_check_ins
  WHERE (car_check_ins.assigned_admin_id = auth.uid())))));

CREATE POLICY "Super admins can view all payments" ON public.payments AS PERMISSIVE FOR SELECT TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Everyone can view active services" ON public.services AS PERMISSIVE FOR SELECT TO PUBLIC USING ((is_active = true));

CREATE POLICY "Super admins can manage all services" ON public.services AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Super admins can manage stock movements" ON public.stock_movements AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Admins can insert car washer users" ON public.users AS PERMISSIVE FOR INSERT TO PUBLIC WITH CHECK (((get_user_role() = 'admin'::user_role) AND (role = 'car_washer'::user_role)));

CREATE POLICY "Admins can view their assigned washers" ON public.users AS PERMISSIVE FOR SELECT TO PUBLIC USING (((get_user_role() = 'admin'::user_role) AND (id IN ( SELECT car_washer_profiles.user_id
   FROM car_washer_profiles
  WHERE (car_washer_profiles.assigned_admin_id = auth.uid())))));

CREATE POLICY "Super admins can update users" ON public.users AS PERMISSIVE FOR UPDATE TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Super admins can view all users" ON public.users AS PERMISSIVE FOR SELECT TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Users can view their own profile" ON public.users AS PERMISSIVE FOR SELECT TO PUBLIC USING ((auth.uid() = id));

CREATE POLICY "Super admins can manage washer loans" ON public.washer_loans AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

CREATE POLICY "Super admins can manage worker tools" ON public.worker_tools AS PERMISSIVE FOR ALL TO PUBLIC USING ((get_user_role() = 'super_admin'::user_role));

REVOKE ALL ON TABLE public.admin_profiles FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.bonuses FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.car_check_ins FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.car_washer_profiles FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.check_in_materials FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.check_in_services FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.commission_settings FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.customer_milestone_achievements FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.customers FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.daily_material_returns FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.dashboard_metrics FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.expenses FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.inventory FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.inventory_movements FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.locations FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.low_stock_alerts FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.material_return_items FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.milestones FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.notifications FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.payment_request FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.payments FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.sales_items FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.sales_transaction_items FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.sales_transactions FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.services FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.stock_items FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.stock_movements FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.tool_return_items FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.users FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.vehicles FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.washer_loans FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.washer_materials FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.washer_performance FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.washer_tools FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON TABLE public.worker_tools FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.calculate_checkin_total() FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.get_user_role() FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.update_customer_stats() FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.update_sales_transaction_items_updated_at() FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.update_stock_balance() FROM PUBLIC, anon, authenticated, service_role;

REVOKE ALL ON FUNCTION public.update_updated_at_column() FROM PUBLIC, anon, authenticated, service_role;

GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.admin_profiles TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.admin_profiles TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.admin_profiles TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.bonuses TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.bonuses TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.bonuses TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.car_check_ins TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.car_check_ins TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.car_check_ins TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.car_washer_profiles TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.car_washer_profiles TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.car_washer_profiles TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.check_in_materials TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.check_in_materials TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.check_in_materials TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.check_in_services TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.check_in_services TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.check_in_services TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.commission_settings TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.commission_settings TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.commission_settings TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.customer_milestone_achievements TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.customer_milestone_achievements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.customer_milestone_achievements TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.customers TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.customers TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.customers TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.daily_material_returns TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.daily_material_returns TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.daily_material_returns TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.dashboard_metrics TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.expenses TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.expenses TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.expenses TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.inventory TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.inventory TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.inventory TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.inventory_movements TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.inventory_movements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.inventory_movements TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.locations TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.locations TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.locations TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.low_stock_alerts TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.material_return_items TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.material_return_items TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.material_return_items TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.milestones TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.milestones TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.milestones TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.notifications TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.notifications TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.notifications TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.payment_request TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.payment_request TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.payment_request TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.payments TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.payments TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.payments TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.sales_items TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.sales_items TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sales_items TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.sales_transaction_items TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.sales_transaction_items TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sales_transaction_items TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.sales_transactions TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.sales_transactions TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.sales_transactions TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.services TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.services TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.services TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.stock_items TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.stock_items TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.stock_items TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.stock_movements TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.stock_movements TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.stock_movements TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.tool_return_items TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.tool_return_items TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.tool_return_items TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.users TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.users TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.users TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.vehicles TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.vehicles TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.vehicles TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.washer_loans TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.washer_loans TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.washer_loans TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.washer_materials TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.washer_materials TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.washer_materials TO service_role;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.washer_performance TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.washer_tools TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.washer_tools TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.washer_tools TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.worker_tools TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON TABLE public.worker_tools TO authenticated;
GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.worker_tools TO service_role;

GRANT EXECUTE ON FUNCTION public.calculate_checkin_total() TO PUBLIC;

GRANT EXECUTE ON FUNCTION public.calculate_checkin_total() TO anon;

GRANT EXECUTE ON FUNCTION public.calculate_checkin_total() TO authenticated;

GRANT EXECUTE ON FUNCTION public.calculate_checkin_total() TO service_role;

GRANT EXECUTE ON FUNCTION public.get_user_role() TO PUBLIC;

GRANT EXECUTE ON FUNCTION public.get_user_role() TO anon;

GRANT EXECUTE ON FUNCTION public.get_user_role() TO authenticated;

GRANT EXECUTE ON FUNCTION public.get_user_role() TO service_role;

GRANT EXECUTE ON FUNCTION public.update_customer_stats() TO PUBLIC;

GRANT EXECUTE ON FUNCTION public.update_customer_stats() TO anon;

GRANT EXECUTE ON FUNCTION public.update_customer_stats() TO authenticated;

GRANT EXECUTE ON FUNCTION public.update_customer_stats() TO service_role;

GRANT EXECUTE ON FUNCTION public.update_sales_transaction_items_updated_at() TO PUBLIC;

GRANT EXECUTE ON FUNCTION public.update_sales_transaction_items_updated_at() TO anon;

GRANT EXECUTE ON FUNCTION public.update_sales_transaction_items_updated_at() TO authenticated;

GRANT EXECUTE ON FUNCTION public.update_sales_transaction_items_updated_at() TO service_role;

GRANT EXECUTE ON FUNCTION public.update_stock_balance() TO PUBLIC;

GRANT EXECUTE ON FUNCTION public.update_stock_balance() TO anon;

GRANT EXECUTE ON FUNCTION public.update_stock_balance() TO authenticated;

GRANT EXECUTE ON FUNCTION public.update_stock_balance() TO service_role;

GRANT EXECUTE ON FUNCTION public.update_updated_at_column() TO PUBLIC;

GRANT EXECUTE ON FUNCTION public.update_updated_at_column() TO anon;

GRANT EXECUTE ON FUNCTION public.update_updated_at_column() TO authenticated;

GRANT EXECUTE ON FUNCTION public.update_updated_at_column() TO service_role;
