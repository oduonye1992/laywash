-- Laywash baseline recovered from the original PostgreSQL 17 system catalogs.
-- This migration includes application database definitions only.

SET LOCAL search_path = public, extensions, pg_catalog;
SET LOCAL check_function_bodies = off;

-- Enum types
CREATE TYPE public.bonus_status AS ENUM ('pending', 'approved', 'paid');

CREATE TYPE public.bonus_type AS ENUM ('customer', 'washer');

CREATE TYPE public.check_in_status AS ENUM ('pending', 'in_progress', 'completed', 'paid', 'cancelled');

CREATE TYPE public.checkin_status AS ENUM ('pending', 'in_progress', 'completed', 'paid');

CREATE TYPE public.entity_type AS ENUM ('check_in', 'payment', 'stock', 'loan', 'bonus');

CREATE TYPE public.loan_status AS ENUM ('pending', 'approved', 'rejected', 'repaid');

CREATE TYPE public.movement_type AS ENUM ('in', 'out');

CREATE TYPE public.notification_type AS ENUM ('info', 'success', 'warning', 'error');

CREATE TYPE public.payment_method_type AS ENUM ('cash', 'card', 'mobile_money', 'pos');

CREATE TYPE public.payment_status_type AS ENUM ('pending', 'paid');

CREATE TYPE public.repayment_method_type AS ENUM ('income_deduction', 'direct_payment');

CREATE TYPE public.service_category AS ENUM ('exterior', 'interior', 'engine', 'vacuum', 'complementary');

CREATE TYPE public.user_role AS ENUM ('super_admin', 'admin', 'car_washer');

-- Tables
CREATE TABLE public.admin_profiles (
    id uuid NOT NULL,
    user_id uuid,
    location uuid,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    address text,
    cv_url text,
    picture_url text,
    next_of_kin jsonb
);

CREATE TABLE public.bonuses (
    id uuid NOT NULL,
    type bonus_type NOT NULL,
    recipient_id uuid NOT NULL,
    amount numeric(10,2) NOT NULL,
    reason text NOT NULL,
    milestone character varying(255),
    status bonus_status,
    approved_by uuid,
    approved_at timestamp with time zone,
    paid_at timestamp with time zone,
    created_at timestamp with time zone,
    bonus_type text,
    service_id uuid,
    item_id uuid,
    milestone_id uuid
);

CREATE TABLE public.car_check_ins (
    id uuid NOT NULL,
    customer_id uuid,
    license_plate character varying(20) NOT NULL,
    vehicle_type character varying(100) NOT NULL,
    vehicle_model character varying(100),
    vehicle_color character varying(50),
    assigned_washer_id uuid,
    assigned_admin_id uuid,
    status check_in_status,
    check_in_time timestamp with time zone,
    estimated_completion_time timestamp with time zone,
    actual_completion_time timestamp with time zone,
    total_amount numeric(10,2),
    payment_status payment_status_type,
    payment_method payment_method_type,
    valuable_items text,
    user_code character varying(10),
    passcode character varying(10),
    remarks text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    wash_type text,
    washer_completion_status boolean,
    reason text,
    sms_sent boolean,
    sms_sent_at timestamp with time zone,
    company_income integer,
    washer_income integer,
    vehicle_make text
);

CREATE TABLE public.car_washer_profiles (
    id uuid NOT NULL,
    user_id uuid,
    assigned_admin_id uuid,
    address text,
    total_earnings numeric(10,2),
    is_available boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    picture_url text,
    next_of_kin jsonb,
    assigned_location uuid,
    payment_request boolean,
    bank_information text
);

CREATE TABLE public.check_in_materials (
    id uuid NOT NULL,
    check_in_id uuid,
    washer_id uuid,
    material_name character varying(100) NOT NULL,
    quantity_used numeric(10,2) NOT NULL,
    usage_date timestamp with time zone,
    created_at timestamp with time zone,
    amount numeric(10,2),
    material_id uuid
);

CREATE TABLE public.check_in_services (
    id uuid NOT NULL,
    check_in_id uuid,
    price numeric(10,2) NOT NULL,
    created_at timestamp with time zone,
    service_name text,
    duration integer,
    service_id uuid,
    company_income integer
);

CREATE TABLE public.commission_settings (
    id uuid NOT NULL,
    admin_percentage integer NOT NULL,
    washer_percentage integer NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.customer_milestone_achievements (
    id uuid NOT NULL,
    customer_id uuid,
    milestone_id uuid,
    achieved_at timestamp with time zone,
    achieved_value numeric NOT NULL,
    reward_claimed boolean,
    claimed_at timestamp with time zone,
    claimed_by uuid,
    notes text
);

CREATE TABLE public.customers (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255),
    phone character varying(20) NOT NULL,
    is_registered boolean,
    registration_date timestamp with time zone,
    total_visits integer,
    total_spent numeric(10,2),
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    date_of_birth date,
    vehicle_id uuid[],
    whatsapp_number text,
    assigned_admin_id uuid
);

CREATE TABLE public.daily_material_returns (
    id uuid NOT NULL,
    washer_id uuid,
    admin_id uuid,
    return_date date NOT NULL,
    total_items_returned integer,
    total_materials_returned integer,
    deductions_amount numeric(10,2),
    status character varying(20),
    admin_notes text,
    washer_notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.expenses (
    id uuid NOT NULL,
    service_type character varying(50) NOT NULL,
    amount numeric(10,2) NOT NULL,
    reason text NOT NULL,
    description text,
    admin_id uuid,
    check_in_id uuid,
    location_id uuid,
    expense_date timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.inventory (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    category character varying(100) NOT NULL,
    unit character varying(50) NOT NULL,
    current_stock integer,
    min_stock_level integer,
    cost_per_unit numeric(10,2) NOT NULL,
    supplier character varying(255),
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    max_stock_level integer,
    quantity integer
);

CREATE TABLE public.inventory_movements (
    id uuid NOT NULL,
    inventory_item_id uuid NOT NULL,
    movement_type character varying(10) NOT NULL,
    quantity integer NOT NULL,
    previous_balance integer NOT NULL,
    new_balance integer NOT NULL,
    reason text NOT NULL,
    admin_id uuid NOT NULL,
    reference_id uuid,
    reference_type character varying(50),
    created_at timestamp with time zone
);

CREATE TABLE public.locations (
    id uuid NOT NULL,
    address text NOT NULL,
    lga text NOT NULL,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.material_return_items (
    id uuid NOT NULL,
    return_id uuid,
    material_id uuid,
    material_name character varying(100) NOT NULL,
    assigned_quantity numeric(10,2) NOT NULL,
    returned_quantity numeric(10,2) NOT NULL,
    used_quantity numeric(10,2) NOT NULL,
    deduction_amount numeric(10,2),
    notes text,
    created_at timestamp with time zone,
    amount numeric(10,2)
);

CREATE TABLE public.milestones (
    id uuid NOT NULL,
    name text NOT NULL,
    description text NOT NULL,
    type text NOT NULL,
    condition jsonb NOT NULL,
    reward jsonb,
    is_active boolean,
    created_by uuid,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    user_id uuid,
    title character varying(255) NOT NULL,
    message text NOT NULL,
    type notification_type NOT NULL,
    is_read boolean,
    related_entity_type entity_type,
    related_entity_id uuid,
    created_at timestamp with time zone
);

CREATE TABLE public.payment_request (
    id uuid NOT NULL,
    washer_id uuid,
    admin_id uuid,
    approval_date date,
    total_earnings numeric(10,2) NOT NULL,
    material_deductions numeric(10,2),
    tool_deductions numeric(10,2),
    status character varying(20),
    admin_notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    amount numeric(10,2) NOT NULL,
    is_advance boolean
);

CREATE TABLE public.payments (
    id uuid NOT NULL,
    check_in_id uuid,
    amount numeric(10,2) NOT NULL,
    payment_method payment_method_type NOT NULL,
    status payment_status_type,
    transaction_id character varying(255),
    processed_by uuid,
    processed_at timestamp with time zone,
    remarks text,
    created_at timestamp with time zone
);

CREATE TABLE public.sales_items (
    id uuid NOT NULL,
    sales_transaction_id uuid,
    inventory_item_id uuid NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    total_price numeric(10,2) NOT NULL,
    created_at timestamp with time zone
);

CREATE TABLE public.sales_transaction_items (
    id uuid NOT NULL,
    sales_transaction_id uuid NOT NULL,
    inventory_id uuid NOT NULL,
    inventory_name text NOT NULL,
    quantity_sold numeric(10,2) NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    total_price numeric(10,2) NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.sales_transactions (
    id uuid NOT NULL,
    customer_id uuid,
    total_amount numeric(10,2) NOT NULL,
    payment_method character varying(50) NOT NULL,
    admin_id uuid NOT NULL,
    status character varying(20),
    remarks text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    inventory_id uuid,
    inventory_name text,
    quantity_sold integer
);

CREATE TABLE public.services (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    base_price numeric(10,2) NOT NULL,
    is_active boolean,
    category service_category NOT NULL,
    estimated_duration integer NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    washer_commission_percentage numeric(5,2),
    company_commission_percentage numeric(5,2),
    max_washers_per_service integer,
    commission_notes text
);

CREATE TABLE public.stock_items (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    category character varying(100) NOT NULL,
    unit character varying(50) NOT NULL,
    current_stock integer,
    minimum_stock integer,
    cost_per_unit numeric(10,2) NOT NULL,
    supplier character varying(255),
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.stock_movements (
    id uuid NOT NULL,
    stock_item_id uuid,
    type movement_type NOT NULL,
    quantity integer NOT NULL,
    previous_balance integer NOT NULL,
    new_balance integer NOT NULL,
    reason text NOT NULL,
    admin_id uuid,
    approved_by_super_admin uuid,
    approved_at timestamp with time zone,
    remarks text,
    created_at timestamp with time zone
);

CREATE TABLE public.tool_return_items (
    id uuid NOT NULL,
    return_id uuid,
    tool_id uuid,
    tool_name character varying(100) NOT NULL,
    assigned_quantity integer NOT NULL,
    returned_quantity integer NOT NULL,
    missing_quantity integer NOT NULL,
    deduction_amount numeric(10,2),
    notes text,
    created_at timestamp with time zone,
    amount integer
);

CREATE TABLE public.users (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    phone character varying(20) NOT NULL,
    role user_role NOT NULL,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

CREATE TABLE public.vehicles (
    id uuid NOT NULL,
    customer_id uuid,
    license_plate character varying(20) NOT NULL,
    vehicle_type character varying(50) NOT NULL,
    vehicle_model character varying(100),
    vehicle_color character varying(50),
    is_primary boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    vehicle_make text
);

CREATE TABLE public.washer_loans (
    id uuid NOT NULL,
    washer_id uuid,
    amount numeric(10,2) NOT NULL,
    reason text NOT NULL,
    status loan_status,
    requested_at timestamp with time zone,
    approved_by uuid,
    approved_at timestamp with time zone,
    repaid_at timestamp with time zone,
    repayment_method repayment_method_type,
    remarks text
);

CREATE TABLE public.washer_materials (
    id uuid NOT NULL,
    washer_id uuid,
    material_name character varying(100) NOT NULL,
    material_type character varying(50) NOT NULL,
    quantity numeric(10,2) NOT NULL,
    unit character varying(20) NOT NULL,
    assigned_date timestamp with time zone,
    returned_quantity numeric(10,2),
    is_returned boolean,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    amount numeric(10,2)
);

CREATE TABLE public.washer_tools (
    id uuid NOT NULL,
    washer_id uuid,
    tool_name character varying(100) NOT NULL,
    tool_type character varying(50) NOT NULL,
    quantity integer NOT NULL,
    assigned_date timestamp with time zone,
    returned_date timestamp with time zone,
    is_returned boolean,
    notes text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    amount integer,
    tool_id uuid,
    returned_quantity integer,
    is_paid boolean,
    expected_return_date timestamp with time zone,
    charged_quantity integer NOT NULL
);

CREATE TABLE public.worker_tools (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    category character varying(100) NOT NULL,
    is_returnable boolean,
    replacement_cost numeric(10,2) NOT NULL,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    amount integer
);

-- Functions
CREATE OR REPLACE FUNCTION public.calculate_checkin_total()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- This is a placeholder function - you can customize pricing logic here
    -- For now, it will use the total_amount provided in the insert/update
    RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.get_user_role()
 RETURNS user_role
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  RETURN (
    SELECT role
    FROM users
    WHERE id = auth.uid()
  );
END;
$function$
;

CREATE OR REPLACE FUNCTION public.update_customer_stats()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.status = 'completed' THEN
        UPDATE customers
        SET total_visits = total_visits + 1,
            total_spent = total_spent + NEW.amount,
            updated_at = NOW()
        WHERE id = (
            SELECT customer_id FROM car_check_ins WHERE id = NEW.check_in_id
        );
    END IF;
    RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.update_sales_transaction_items_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.update_stock_balance()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE stock_items
        SET current_stock = NEW.new_balance,
            updated_at = NOW()
        WHERE id = NEW.stock_item_id;
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$function$
;

-- Column defaults
ALTER TABLE public.admin_profiles ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.admin_profiles ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.admin_profiles ALTER COLUMN next_of_kin SET DEFAULT '[]'::jsonb;

ALTER TABLE public.admin_profiles ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.bonuses ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.bonuses ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.bonuses ALTER COLUMN status SET DEFAULT 'pending'::bonus_status;

ALTER TABLE public.car_check_ins ALTER COLUMN check_in_time SET DEFAULT now();

ALTER TABLE public.car_check_ins ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.car_check_ins ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.car_check_ins ALTER COLUMN payment_status SET DEFAULT 'pending'::payment_status_type;

ALTER TABLE public.car_check_ins ALTER COLUMN sms_sent SET DEFAULT false;

ALTER TABLE public.car_check_ins ALTER COLUMN status SET DEFAULT 'pending'::check_in_status;

ALTER TABLE public.car_check_ins ALTER COLUMN total_amount SET DEFAULT 0;

ALTER TABLE public.car_check_ins ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.car_washer_profiles ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.car_washer_profiles ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.car_washer_profiles ALTER COLUMN is_available SET DEFAULT true;

ALTER TABLE public.car_washer_profiles ALTER COLUMN next_of_kin SET DEFAULT '[]'::jsonb;

ALTER TABLE public.car_washer_profiles ALTER COLUMN total_earnings SET DEFAULT 0;

ALTER TABLE public.car_washer_profiles ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.check_in_materials ALTER COLUMN amount SET DEFAULT 0;

ALTER TABLE public.check_in_materials ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.check_in_materials ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.check_in_materials ALTER COLUMN usage_date SET DEFAULT now();

ALTER TABLE public.check_in_services ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.check_in_services ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.commission_settings ALTER COLUMN admin_percentage SET DEFAULT 60;

ALTER TABLE public.commission_settings ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.commission_settings ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.commission_settings ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.commission_settings ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.commission_settings ALTER COLUMN washer_percentage SET DEFAULT 40;

ALTER TABLE public.customer_milestone_achievements ALTER COLUMN achieved_at SET DEFAULT now();

ALTER TABLE public.customer_milestone_achievements ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.customer_milestone_achievements ALTER COLUMN reward_claimed SET DEFAULT false;

ALTER TABLE public.customers ALTER COLUMN assigned_admin_id SET DEFAULT 'a2f1a1ca-6de5-41fb-8ee1-102a10b02693'::uuid;

ALTER TABLE public.customers ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.customers ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.customers ALTER COLUMN is_registered SET DEFAULT false;

ALTER TABLE public.customers ALTER COLUMN total_spent SET DEFAULT 0;

ALTER TABLE public.customers ALTER COLUMN total_visits SET DEFAULT 0;

ALTER TABLE public.customers ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.daily_material_returns ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.daily_material_returns ALTER COLUMN deductions_amount SET DEFAULT 0;

ALTER TABLE public.daily_material_returns ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.daily_material_returns ALTER COLUMN status SET DEFAULT 'pending'::character varying;

ALTER TABLE public.daily_material_returns ALTER COLUMN total_items_returned SET DEFAULT 0;

ALTER TABLE public.daily_material_returns ALTER COLUMN total_materials_returned SET DEFAULT 0;

ALTER TABLE public.daily_material_returns ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.expenses ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.expenses ALTER COLUMN expense_date SET DEFAULT now();

ALTER TABLE public.expenses ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.expenses ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.inventory ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.inventory ALTER COLUMN current_stock SET DEFAULT 0;

ALTER TABLE public.inventory ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.inventory ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.inventory ALTER COLUMN min_stock_level SET DEFAULT 0;

ALTER TABLE public.inventory ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.inventory_movements ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.inventory_movements ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.locations ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.locations ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.locations ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.locations ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.material_return_items ALTER COLUMN amount SET DEFAULT 0;

ALTER TABLE public.material_return_items ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.material_return_items ALTER COLUMN deduction_amount SET DEFAULT 0;

ALTER TABLE public.material_return_items ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.milestones ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.milestones ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.milestones ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.milestones ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.notifications ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.notifications ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.notifications ALTER COLUMN is_read SET DEFAULT false;

ALTER TABLE public.payment_request ALTER COLUMN amount SET DEFAULT 0;

ALTER TABLE public.payment_request ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.payment_request ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.payment_request ALTER COLUMN material_deductions SET DEFAULT 0;

ALTER TABLE public.payment_request ALTER COLUMN status SET DEFAULT 'pending'::character varying;

ALTER TABLE public.payment_request ALTER COLUMN tool_deductions SET DEFAULT 0;

ALTER TABLE public.payment_request ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.payments ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.payments ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.payments ALTER COLUMN processed_at SET DEFAULT now();

ALTER TABLE public.payments ALTER COLUMN status SET DEFAULT 'pending'::payment_status_type;

ALTER TABLE public.sales_items ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.sales_items ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.sales_transaction_items ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.sales_transaction_items ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.sales_transaction_items ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.sales_transactions ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.sales_transactions ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.sales_transactions ALTER COLUMN status SET DEFAULT 'completed'::character varying;

ALTER TABLE public.sales_transactions ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.services ALTER COLUMN company_commission_percentage SET DEFAULT 60.00;

ALTER TABLE public.services ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.services ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.services ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.services ALTER COLUMN max_washers_per_service SET DEFAULT 2;

ALTER TABLE public.services ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.services ALTER COLUMN washer_commission_percentage SET DEFAULT 40.00;

ALTER TABLE public.stock_items ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.stock_items ALTER COLUMN current_stock SET DEFAULT 0;

ALTER TABLE public.stock_items ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.stock_items ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.stock_items ALTER COLUMN minimum_stock SET DEFAULT 0;

ALTER TABLE public.stock_items ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.stock_movements ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.stock_movements ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.tool_return_items ALTER COLUMN amount SET DEFAULT 0;

ALTER TABLE public.tool_return_items ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.tool_return_items ALTER COLUMN deduction_amount SET DEFAULT 0;

ALTER TABLE public.tool_return_items ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.users ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.users ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.users ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.users ALTER COLUMN role SET DEFAULT 'car_washer'::user_role;

ALTER TABLE public.users ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.vehicles ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.vehicles ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.vehicles ALTER COLUMN is_primary SET DEFAULT false;

ALTER TABLE public.vehicles ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.washer_loans ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.washer_loans ALTER COLUMN requested_at SET DEFAULT now();

ALTER TABLE public.washer_loans ALTER COLUMN status SET DEFAULT 'pending'::loan_status;

ALTER TABLE public.washer_materials ALTER COLUMN amount SET DEFAULT 0;

ALTER TABLE public.washer_materials ALTER COLUMN assigned_date SET DEFAULT now();

ALTER TABLE public.washer_materials ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.washer_materials ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.washer_materials ALTER COLUMN is_returned SET DEFAULT false;

ALTER TABLE public.washer_materials ALTER COLUMN returned_quantity SET DEFAULT 0;

ALTER TABLE public.washer_materials ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.washer_tools ALTER COLUMN assigned_date SET DEFAULT now();

ALTER TABLE public.washer_tools ALTER COLUMN charged_quantity SET DEFAULT 0;

ALTER TABLE public.washer_tools ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.washer_tools ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.washer_tools ALTER COLUMN is_returned SET DEFAULT false;

ALTER TABLE public.washer_tools ALTER COLUMN quantity SET DEFAULT 1;

ALTER TABLE public.washer_tools ALTER COLUMN updated_at SET DEFAULT now();

ALTER TABLE public.worker_tools ALTER COLUMN created_at SET DEFAULT now();

ALTER TABLE public.worker_tools ALTER COLUMN id SET DEFAULT gen_random_uuid();

ALTER TABLE public.worker_tools ALTER COLUMN is_active SET DEFAULT true;

ALTER TABLE public.worker_tools ALTER COLUMN is_returnable SET DEFAULT true;

ALTER TABLE public.worker_tools ALTER COLUMN updated_at SET DEFAULT now();

-- Primary keys, uniqueness and check constraints
ALTER TABLE public.admin_profiles ADD CONSTRAINT admin_profiles_pkey PRIMARY KEY (id);

ALTER TABLE public.bonuses ADD CONSTRAINT bonuses_pkey PRIMARY KEY (id);

ALTER TABLE public.car_check_ins ADD CONSTRAINT car_check_ins_pkey PRIMARY KEY (id);

ALTER TABLE public.car_washer_profiles ADD CONSTRAINT car_washer_profiles_pkey PRIMARY KEY (id);

ALTER TABLE public.car_washer_profiles ADD CONSTRAINT car_washer_profiles_user_id_key UNIQUE (user_id);

ALTER TABLE public.check_in_materials ADD CONSTRAINT check_in_materials_pkey PRIMARY KEY (id);

ALTER TABLE public.check_in_services ADD CONSTRAINT check_in_services_pkey PRIMARY KEY (id);

ALTER TABLE public.commission_settings ADD CONSTRAINT commission_settings_pkey PRIMARY KEY (id);

ALTER TABLE public.customer_milestone_achievements ADD CONSTRAINT customer_milestone_achievements_pkey PRIMARY KEY (id);

ALTER TABLE public.customers ADD CONSTRAINT customers_pkey PRIMARY KEY (id);

ALTER TABLE public.daily_material_returns ADD CONSTRAINT daily_material_returns_pkey PRIMARY KEY (id);

ALTER TABLE public.expenses ADD CONSTRAINT expenses_amount_check CHECK (amount > 0::numeric);

ALTER TABLE public.expenses ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);

ALTER TABLE public.expenses ADD CONSTRAINT expenses_service_type_check CHECK (service_type::text = ANY (ARRAY['checkin'::character varying::text, 'salary'::character varying::text, 'sales'::character varying::text, 'expenses'::character varying::text, 'free_will'::character varying::text, 'deposit_to_bank_carwash'::character varying::text, 'deposit_to_bank_sales'::character varying::text, 'deposit_to_bank'::character varying::text, 'other'::character varying::text]));

ALTER TABLE public.inventory ADD CONSTRAINT stock_items_pkey PRIMARY KEY (id);

ALTER TABLE public.inventory_movements ADD CONSTRAINT inventory_movements_movement_type_check CHECK (movement_type::text = ANY (ARRAY['in'::character varying, 'out'::character varying, 'initial'::character varying, 'stock_in'::character varying, 'stock_out'::character varying, 'sale'::character varying, 'bonus'::character varying]::text[]));

ALTER TABLE public.inventory_movements ADD CONSTRAINT inventory_movements_pkey PRIMARY KEY (id);

ALTER TABLE public.locations ADD CONSTRAINT locations_pkey PRIMARY KEY (id);

ALTER TABLE public.material_return_items ADD CONSTRAINT material_return_items_pkey PRIMARY KEY (id);

ALTER TABLE public.milestones ADD CONSTRAINT milestones_pkey PRIMARY KEY (id);

ALTER TABLE public.milestones ADD CONSTRAINT milestones_type_check CHECK (type = ANY (ARRAY['visits'::text, 'spending'::text, 'custom'::text]));

ALTER TABLE public.notifications ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);

ALTER TABLE public.payment_request ADD CONSTRAINT payment_approvals_pkey PRIMARY KEY (id);

ALTER TABLE public.payments ADD CONSTRAINT payments_pkey PRIMARY KEY (id);

ALTER TABLE public.sales_items ADD CONSTRAINT sales_items_pkey PRIMARY KEY (id);

ALTER TABLE public.sales_transaction_items ADD CONSTRAINT sales_transaction_items_pkey PRIMARY KEY (id);

ALTER TABLE public.sales_transaction_items ADD CONSTRAINT sales_transaction_items_quantity_sold_check CHECK (quantity_sold > 0::numeric);

ALTER TABLE public.sales_transaction_items ADD CONSTRAINT sales_transaction_items_total_price_check CHECK (total_price > 0::numeric);

ALTER TABLE public.sales_transaction_items ADD CONSTRAINT sales_transaction_items_unit_price_check CHECK (unit_price > 0::numeric);

ALTER TABLE public.sales_transactions ADD CONSTRAINT sales_transactions_pkey PRIMARY KEY (id);

ALTER TABLE public.services ADD CONSTRAINT check_commission_percentage_range CHECK (washer_commission_percentage >= 0.00 AND washer_commission_percentage <= 100.00);

ALTER TABLE public.services ADD CONSTRAINT check_commission_percentages CHECK ((washer_commission_percentage + company_commission_percentage) = 100.00);

ALTER TABLE public.services ADD CONSTRAINT check_max_washers_positive CHECK (max_washers_per_service > 0);

ALTER TABLE public.services ADD CONSTRAINT services_pkey PRIMARY KEY (id);

ALTER TABLE public.stock_items ADD CONSTRAINT stock_items_pkey1 PRIMARY KEY (id);

ALTER TABLE public.stock_movements ADD CONSTRAINT stock_movements_pkey PRIMARY KEY (id);

ALTER TABLE public.tool_return_items ADD CONSTRAINT tool_return_items_pkey PRIMARY KEY (id);

ALTER TABLE public.users ADD CONSTRAINT users_email_key UNIQUE (email);

ALTER TABLE public.users ADD CONSTRAINT users_pkey PRIMARY KEY (id);

ALTER TABLE public.vehicles ADD CONSTRAINT vehicles_license_plate_key UNIQUE (license_plate);

ALTER TABLE public.vehicles ADD CONSTRAINT vehicles_pkey PRIMARY KEY (id);

ALTER TABLE public.washer_loans ADD CONSTRAINT washer_loans_pkey PRIMARY KEY (id);

ALTER TABLE public.washer_materials ADD CONSTRAINT washer_materials_pkey PRIMARY KEY (id);

ALTER TABLE public.washer_tools ADD CONSTRAINT washer_tools_pkey PRIMARY KEY (id);

ALTER TABLE public.worker_tools ADD CONSTRAINT worker_tools_pkey PRIMARY KEY (id);

-- Indexes
CREATE INDEX idx_bonuses_recipient ON public.bonuses USING btree (recipient_id);

CREATE INDEX idx_bonuses_status ON public.bonuses USING btree (status);

CREATE INDEX idx_bonuses_type ON public.bonuses USING btree (type);

CREATE INDEX idx_car_check_ins_admin ON public.car_check_ins USING btree (assigned_admin_id);

CREATE INDEX idx_car_check_ins_check_in_time ON public.car_check_ins USING btree (check_in_time);

CREATE INDEX idx_car_check_ins_customer ON public.car_check_ins USING btree (customer_id);

CREATE INDEX idx_car_check_ins_payment_status ON public.car_check_ins USING btree (payment_status);

CREATE INDEX idx_car_check_ins_sms_sent ON public.car_check_ins USING btree (sms_sent);

CREATE INDEX idx_car_check_ins_sms_sent_at ON public.car_check_ins USING btree (sms_sent_at);

CREATE INDEX idx_car_check_ins_status ON public.car_check_ins USING btree (status);

CREATE INDEX idx_car_check_ins_washer ON public.car_check_ins USING btree (assigned_washer_id);

CREATE INDEX idx_check_in_materials_check_in_id ON public.check_in_materials USING btree (check_in_id);

CREATE INDEX idx_check_in_materials_washer_id ON public.check_in_materials USING btree (washer_id);

CREATE INDEX idx_check_in_services_check_in ON public.check_in_services USING btree (check_in_id);

CREATE INDEX idx_customers_email ON public.customers USING btree (email);

CREATE INDEX idx_customers_is_registered ON public.customers USING btree (is_registered);

CREATE INDEX idx_daily_material_returns_date ON public.daily_material_returns USING btree (return_date);

CREATE INDEX idx_daily_material_returns_washer_id ON public.daily_material_returns USING btree (washer_id);

CREATE INDEX idx_expenses_admin_id ON public.expenses USING btree (admin_id);

CREATE INDEX idx_expenses_created_at ON public.expenses USING btree (created_at);

CREATE INDEX idx_expenses_expense_date ON public.expenses USING btree (expense_date);

CREATE INDEX idx_expenses_location_id ON public.expenses USING btree (location_id);

CREATE INDEX idx_expenses_service_type ON public.expenses USING btree (service_type);

CREATE INDEX idx_locations_lga ON public.locations USING btree (lga);

CREATE INDEX idx_notifications_is_read ON public.notifications USING btree (is_read);

CREATE INDEX idx_notifications_type ON public.notifications USING btree (type);

CREATE INDEX idx_notifications_user ON public.notifications USING btree (user_id);

CREATE INDEX idx_payment_approvals_date ON public.payment_request USING btree (approval_date);

CREATE INDEX idx_payment_approvals_washer_id ON public.payment_request USING btree (washer_id);

CREATE INDEX idx_payment_request_admin_id ON public.payment_request USING btree (admin_id);

CREATE INDEX idx_payment_request_amount ON public.payment_request USING btree (amount);

CREATE INDEX idx_payment_request_created_at ON public.payment_request USING btree (created_at);

CREATE INDEX idx_payment_request_status ON public.payment_request USING btree (status);

CREATE INDEX idx_payment_request_washer_id ON public.payment_request USING btree (washer_id);

CREATE INDEX idx_payments_check_in ON public.payments USING btree (check_in_id);

CREATE INDEX idx_payments_method ON public.payments USING btree (payment_method);

CREATE INDEX idx_payments_processed_at ON public.payments USING btree (processed_at);

CREATE INDEX idx_payments_status ON public.payments USING btree (status);

CREATE INDEX idx_sales_transaction_items_created_at ON public.sales_transaction_items USING btree (created_at);

CREATE INDEX idx_sales_transaction_items_inventory_id ON public.sales_transaction_items USING btree (inventory_id);

CREATE INDEX idx_sales_transaction_items_transaction_id ON public.sales_transaction_items USING btree (sales_transaction_id);

CREATE INDEX idx_sales_transactions_inventory_id ON public.sales_transactions USING btree (inventory_id);

CREATE INDEX idx_sales_transactions_inventory_name ON public.sales_transactions USING btree (inventory_name);

CREATE INDEX idx_services_category ON public.services USING btree (category);

CREATE INDEX idx_services_commission ON public.services USING btree (washer_commission_percentage, company_commission_percentage);

CREATE INDEX idx_services_is_active ON public.services USING btree (is_active);

CREATE INDEX idx_stock_items_category ON public.inventory USING btree (category);

CREATE INDEX idx_stock_items_is_active ON public.inventory USING btree (is_active);

CREATE INDEX idx_stock_movements_admin ON public.stock_movements USING btree (admin_id);

CREATE INDEX idx_stock_movements_item ON public.stock_movements USING btree (stock_item_id);

CREATE INDEX idx_stock_movements_type ON public.stock_movements USING btree (type);

CREATE INDEX idx_users_email ON public.users USING btree (email);

CREATE INDEX idx_users_is_active ON public.users USING btree (is_active);

CREATE INDEX idx_users_role ON public.users USING btree (role);

CREATE INDEX idx_washer_loans_approved_by ON public.washer_loans USING btree (approved_by);

CREATE INDEX idx_washer_loans_status ON public.washer_loans USING btree (status);

CREATE INDEX idx_washer_loans_washer ON public.washer_loans USING btree (washer_id);

CREATE INDEX idx_washer_materials_washer_id ON public.washer_materials USING btree (washer_id);

CREATE INDEX idx_washer_tools_washer_id ON public.washer_tools USING btree (washer_id);

CREATE INDEX idx_worker_tools_category ON public.worker_tools USING btree (category);

CREATE INDEX idx_worker_tools_is_active ON public.worker_tools USING btree (is_active);

CREATE INDEX stock_items_category_idx ON public.stock_items USING btree (category);

CREATE INDEX stock_items_is_active_idx ON public.stock_items USING btree (is_active);

-- Foreign keys
ALTER TABLE public.admin_profiles ADD CONSTRAINT admin_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.admin_profiles ADD CONSTRAINT fk_admin_location FOREIGN KEY (location) REFERENCES locations(id);

ALTER TABLE public.bonuses ADD CONSTRAINT bonuses_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES users(id);

ALTER TABLE public.bonuses ADD CONSTRAINT bonuses_item_id_fkey FOREIGN KEY (item_id) REFERENCES inventory(id);

ALTER TABLE public.bonuses ADD CONSTRAINT bonuses_milestone_id_fkey FOREIGN KEY (milestone_id) REFERENCES milestones(id);

ALTER TABLE public.bonuses ADD CONSTRAINT bonuses_service_id_fkey FOREIGN KEY (service_id) REFERENCES services(id);

ALTER TABLE public.car_check_ins ADD CONSTRAINT car_check_ins_assigned_admin_id_fkey FOREIGN KEY (assigned_admin_id) REFERENCES users(id);

ALTER TABLE public.car_check_ins ADD CONSTRAINT car_check_ins_assigned_washer_id_fkey FOREIGN KEY (assigned_washer_id) REFERENCES users(id);

ALTER TABLE public.car_check_ins ADD CONSTRAINT car_check_ins_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);

ALTER TABLE public.car_washer_profiles ADD CONSTRAINT car_washer_profiles_assigned_admin_id_fkey FOREIGN KEY (assigned_admin_id) REFERENCES users(id);

ALTER TABLE public.car_washer_profiles ADD CONSTRAINT car_washer_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.car_washer_profiles ADD CONSTRAINT fk_washer_location FOREIGN KEY (assigned_location) REFERENCES locations(id);

ALTER TABLE public.check_in_materials ADD CONSTRAINT check_in_materials_check_in_id_fkey FOREIGN KEY (check_in_id) REFERENCES car_check_ins(id) ON DELETE CASCADE;

ALTER TABLE public.check_in_materials ADD CONSTRAINT check_in_materials_material_id_fkey FOREIGN KEY (material_id) REFERENCES washer_tools(id);

ALTER TABLE public.check_in_materials ADD CONSTRAINT check_in_materials_washer_id_fkey FOREIGN KEY (washer_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.check_in_services ADD CONSTRAINT check_in_services_check_in_id_fkey FOREIGN KEY (check_in_id) REFERENCES car_check_ins(id) ON DELETE CASCADE;

ALTER TABLE public.check_in_services ADD CONSTRAINT check_in_services_service_id_fkey FOREIGN KEY (service_id) REFERENCES services(id);

ALTER TABLE public.customer_milestone_achievements ADD CONSTRAINT customer_milestone_achievements_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);

ALTER TABLE public.customer_milestone_achievements ADD CONSTRAINT customer_milestone_achievements_milestone_id_fkey FOREIGN KEY (milestone_id) REFERENCES milestones(id);

ALTER TABLE public.customer_milestone_achievements ADD CONSTRAINT customer_milestone_achievements_claimed_by_fkey FOREIGN KEY (claimed_by) REFERENCES users(id);

ALTER TABLE public.customers ADD CONSTRAINT customers_assigned_admin_id_fkey FOREIGN KEY (assigned_admin_id) REFERENCES users(id);

ALTER TABLE public.daily_material_returns ADD CONSTRAINT daily_material_returns_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.daily_material_returns ADD CONSTRAINT daily_material_returns_washer_id_fkey FOREIGN KEY (washer_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.expenses ADD CONSTRAINT expenses_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE SET NULL;

ALTER TABLE public.expenses ADD CONSTRAINT expenses_check_in_id_fkey FOREIGN KEY (check_in_id) REFERENCES car_check_ins(id) ON DELETE SET NULL;

ALTER TABLE public.expenses ADD CONSTRAINT expenses_location_id_fkey FOREIGN KEY (location_id) REFERENCES locations(id) ON DELETE SET NULL;

ALTER TABLE public.inventory_movements ADD CONSTRAINT inventory_movements_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES users(id);

ALTER TABLE public.inventory_movements ADD CONSTRAINT inventory_movements_inventory_item_id_fkey FOREIGN KEY (inventory_item_id) REFERENCES inventory(id);

ALTER TABLE public.material_return_items ADD CONSTRAINT material_return_items_material_id_fkey FOREIGN KEY (material_id) REFERENCES washer_materials(id) ON DELETE CASCADE;

ALTER TABLE public.material_return_items ADD CONSTRAINT material_return_items_return_id_fkey FOREIGN KEY (return_id) REFERENCES daily_material_returns(id) ON DELETE CASCADE;

ALTER TABLE public.milestones ADD CONSTRAINT milestones_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE public.notifications ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE public.payment_request ADD CONSTRAINT payment_approvals_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.payment_request ADD CONSTRAINT payment_request_washer_id_fkey FOREIGN KEY (washer_id) REFERENCES car_washer_profiles(user_id);

ALTER TABLE public.payments ADD CONSTRAINT payments_check_in_id_fkey FOREIGN KEY (check_in_id) REFERENCES car_check_ins(id);

ALTER TABLE public.payments ADD CONSTRAINT payments_processed_by_fkey FOREIGN KEY (processed_by) REFERENCES users(id);

ALTER TABLE public.sales_items ADD CONSTRAINT sales_items_inventory_item_id_fkey FOREIGN KEY (inventory_item_id) REFERENCES inventory(id);

ALTER TABLE public.sales_items ADD CONSTRAINT sales_items_sales_transaction_id_fkey FOREIGN KEY (sales_transaction_id) REFERENCES sales_transactions(id) ON DELETE CASCADE;

ALTER TABLE public.sales_transaction_items ADD CONSTRAINT sales_transaction_items_inventory_id_fkey FOREIGN KEY (inventory_id) REFERENCES inventory(id) ON DELETE CASCADE;

ALTER TABLE public.sales_transaction_items ADD CONSTRAINT sales_transaction_items_sales_transaction_id_fkey FOREIGN KEY (sales_transaction_id) REFERENCES sales_transactions(id) ON DELETE CASCADE;

ALTER TABLE public.sales_transactions ADD CONSTRAINT sales_transactions_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES users(id);

ALTER TABLE public.sales_transactions ADD CONSTRAINT sales_transactions_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);

ALTER TABLE public.sales_transactions ADD CONSTRAINT sales_transactions_inventory_id_fkey FOREIGN KEY (inventory_id) REFERENCES inventory(id) ON DELETE SET NULL;

ALTER TABLE public.stock_movements ADD CONSTRAINT stock_movements_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES users(id);

ALTER TABLE public.stock_movements ADD CONSTRAINT stock_movements_approved_by_super_admin_fkey FOREIGN KEY (approved_by_super_admin) REFERENCES users(id);

ALTER TABLE public.stock_movements ADD CONSTRAINT stock_movements_stock_item_id_fkey FOREIGN KEY (stock_item_id) REFERENCES inventory(id);

ALTER TABLE public.tool_return_items ADD CONSTRAINT tool_return_items_return_id_fkey FOREIGN KEY (return_id) REFERENCES daily_material_returns(id) ON DELETE CASCADE;

ALTER TABLE public.tool_return_items ADD CONSTRAINT tool_return_items_tool_id_fkey FOREIGN KEY (tool_id) REFERENCES washer_tools(id) ON DELETE CASCADE;

ALTER TABLE public.vehicles ADD CONSTRAINT vehicles_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE;

ALTER TABLE public.washer_loans ADD CONSTRAINT washer_loans_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES users(id);

ALTER TABLE public.washer_loans ADD CONSTRAINT washer_loans_washer_id_fkey FOREIGN KEY (washer_id) REFERENCES users(id);

ALTER TABLE public.washer_materials ADD CONSTRAINT washer_materials_washer_id_fkey FOREIGN KEY (washer_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE public.washer_tools ADD CONSTRAINT washer_tools_tool_id_fkey FOREIGN KEY (tool_id) REFERENCES worker_tools(id);

ALTER TABLE public.washer_tools ADD CONSTRAINT washer_tools_washer_id_fkey FOREIGN KEY (washer_id) REFERENCES users(id) ON DELETE CASCADE;

-- Views
CREATE VIEW public.dashboard_metrics AS
 SELECT count(*) AS total_check_ins,
    count(
        CASE
            WHEN status = 'completed'::check_in_status THEN 1
            ELSE NULL::integer
        END) AS completed_check_ins,
    count(
        CASE
            WHEN status = 'pending'::check_in_status THEN 1
            ELSE NULL::integer
        END) AS pending_check_ins,
    sum(
        CASE
            WHEN payment_status = 'paid'::payment_status_type THEN total_amount
            ELSE 0::numeric
        END) AS total_revenue,
    count(DISTINCT assigned_washer_id) AS active_washers
   FROM car_check_ins
  WHERE date(check_in_time) = CURRENT_DATE;

CREATE VIEW public.low_stock_alerts AS
 SELECT id,
    name,
    category,
    current_stock,
    min_stock_level AS minimum_stock,
    min_stock_level - current_stock AS needed_quantity
   FROM inventory
  WHERE current_stock <= min_stock_level AND is_active = true;

CREATE VIEW public.washer_performance AS
 SELECT u.id AS washer_id,
    u.name AS washer_name,
    count(c.id) AS cars_washed,
    sum(c.total_amount) AS total_earnings,
    avg(c.total_amount) AS avg_per_car
   FROM users u
     LEFT JOIN car_check_ins c ON u.id = c.assigned_washer_id
  WHERE u.role = 'car_washer'::user_role AND c.status = 'completed'::check_in_status
  GROUP BY u.id, u.name;

-- Triggers
CREATE TRIGGER update_admin_profiles_updated_at BEFORE UPDATE ON admin_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_car_check_ins_updated_at BEFORE UPDATE ON car_check_ins FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_car_washer_profiles_updated_at BEFORE UPDATE ON car_washer_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_stock_items_updated_at BEFORE UPDATE ON inventory FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_payment_request_updated_at BEFORE UPDATE ON payment_request FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customer_after_payment AFTER INSERT ON payments FOR EACH ROW EXECUTE FUNCTION update_customer_stats();

CREATE TRIGGER update_sales_transaction_items_updated_at BEFORE UPDATE ON sales_transaction_items FOR EACH ROW EXECUTE FUNCTION update_sales_transaction_items_updated_at();

CREATE TRIGGER update_services_updated_at BEFORE UPDATE ON services FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_stock_after_movement AFTER INSERT ON stock_movements FOR EACH ROW EXECUTE FUNCTION update_stock_balance();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_worker_tools_updated_at BEFORE UPDATE ON worker_tools FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Object comments
COMMENT ON TABLE public.expenses IS 'Tracks various types of business expenses including free services, salaries, and other costs';

COMMENT ON TABLE public.sales_transaction_items IS 'Tracks detailed inventory items sold in each sales transaction';

COMMENT ON TABLE public.stock_items IS 'This is a duplicate of inventory';

-- Column comments
COMMENT ON COLUMN public.car_check_ins.sms_sent IS 'Indicates whether an SMS has been sent to the customer for this check-in';

COMMENT ON COLUMN public.car_check_ins.sms_sent_at IS 'Timestamp when the SMS was sent to the customer';

COMMENT ON COLUMN public.expenses.admin_id IS 'Admin who recorded the expense';

COMMENT ON COLUMN public.expenses.amount IS 'Amount of the expense in Naira';

COMMENT ON COLUMN public.expenses.check_in_id IS 'Related check-in if expense is for a free car wash';

COMMENT ON COLUMN public.expenses.description IS 'Detailed description of the expense';

COMMENT ON COLUMN public.expenses.expense_date IS 'Date when the expense actually occurred';

COMMENT ON COLUMN public.expenses.location_id IS 'Location where expense occurred';

COMMENT ON COLUMN public.expenses.reason IS 'Brief reason for the expense';

COMMENT ON COLUMN public.expenses.service_type IS 'Type of expense: checkin (free car wash), salary (admin/washer pay), sales (free sales), free_will (voluntary), deposit_to_bank (bank deposits), other';

COMMENT ON COLUMN public.payment_request.amount IS 'The actual amount requested for withdrawal by the washer';

COMMENT ON COLUMN public.sales_transaction_items.inventory_id IS 'Reference to the inventory item sold';

COMMENT ON COLUMN public.sales_transaction_items.inventory_name IS 'Name of the inventory item for display purposes (snapshot at time of sale)';

COMMENT ON COLUMN public.sales_transaction_items.quantity_sold IS 'Amount of inventory item sold in this transaction';

COMMENT ON COLUMN public.sales_transaction_items.sales_transaction_id IS 'Reference to the sales transaction';

COMMENT ON COLUMN public.sales_transaction_items.total_price IS 'Total price for this inventory item (quantity_sold * unit_price)';

COMMENT ON COLUMN public.sales_transaction_items.unit_price IS 'Price per unit of the inventory item at time of sale';

COMMENT ON COLUMN public.sales_transactions.inventory_id IS 'Reference to the inventory item sold in this transaction';

COMMENT ON COLUMN public.sales_transactions.inventory_name IS 'Name of the inventory item at time of sale (snapshot for historical accuracy)';

COMMENT ON COLUMN public.services.commission_notes IS 'Additional notes about commission structure for this service';

COMMENT ON COLUMN public.services.company_commission_percentage IS 'Percentage of service price that goes to company (0-100)';

COMMENT ON COLUMN public.services.max_washers_per_service IS 'Maximum number of washers that can work on this service';

COMMENT ON COLUMN public.services.washer_commission_percentage IS 'Percentage of service price that goes to washer (0-100)';
