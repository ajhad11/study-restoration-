-- =============================================================================
-- BuildTrack Database Migration: Initial Schema
-- 14 Relational Tables + Views + RLS + Triggers + Storage
-- All UUIDs and types are strictly RFC-4122 hexadecimal compliant.
-- Re-runnable: uses IF NOT EXISTS and DROP POLICY IF EXISTS throughout.
-- =============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. PROFILES TABLE (Linked to auth.users)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    full_name TEXT NOT NULL,
    phone TEXT,
    role TEXT NOT NULL CHECK (role IN ('admin', 'supervisor')),
    employee_code TEXT UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_employee_code ON public.profiles(employee_code);

-- -----------------------------------------------------------------------------
-- 2. CLIENTS TABLE
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.clients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    phone TEXT,
    email TEXT,
    address TEXT,
    notes TEXT,
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_clients_name ON public.clients(name);
CREATE INDEX IF NOT EXISTS idx_clients_is_archived ON public.clients(is_archived);

-- -----------------------------------------------------------------------------
-- 3. PROJECTS TABLE
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
    site_address TEXT,
    start_date DATE,
    expected_completion_date DATE,
    status TEXT NOT NULL DEFAULT 'in_progress' CHECK (status IN ('planning', 'in_progress', 'on_hold', 'completed', 'archived')),
    agreed_construction_cost NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (agreed_construction_cost >= 0),
    planning_designing_charges NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (planning_designing_charges >= 0),
    other_charges NUMERIC(14, 2) NOT NULL DEFAULT 0.00 CHECK (other_charges >= 0),
    notes TEXT,
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_projects_client_id ON public.projects(client_id);
CREATE INDEX IF NOT EXISTS idx_projects_status ON public.projects(status);
CREATE INDEX IF NOT EXISTS idx_projects_is_archived ON public.projects(is_archived);

-- -----------------------------------------------------------------------------
-- 4. PROJECT_SUPERVISORS (Junction table for site assignments)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.project_supervisors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id UUID NOT NULL REFERENCES public.projects(id) ON DELETE CASCADE,
    supervisor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT unique_project_supervisor UNIQUE (project_id, supervisor_id)
);

CREATE INDEX IF NOT EXISTS idx_ps_project ON public.project_supervisors(project_id);
CREATE INDEX IF NOT EXISTS idx_ps_supervisor ON public.project_supervisors(supervisor_id);

-- -----------------------------------------------------------------------------
-- 5. CLIENT_PAYMENTS
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.client_payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
    project_id UUID REFERENCES public.projects(id) ON DELETE SET NULL,
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(14, 2) NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL DEFAULT 'bank_transfer' CHECK (payment_method IN ('cash', 'bank_transfer', 'cheque', 'upi', 'neft', 'rtgs', 'other')),
    reference_number TEXT,
    notes TEXT,
    recorded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_cp_client ON public.client_payments(client_id);
CREATE INDEX IF NOT EXISTS idx_cp_project ON public.client_payments(project_id);
CREATE INDEX IF NOT EXISTS idx_cp_date ON public.client_payments(payment_date);

-- -----------------------------------------------------------------------------
-- 6. COMPANY_TRANSACTIONS (Overhead income and office expenses)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.company_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense')),
    transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
    category TEXT NOT NULL,
    description TEXT NOT NULL,
    amount NUMERIC(14, 2) NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL DEFAULT 'bank_transfer',
    reference_number TEXT,
    attachment_url TEXT,
    project_id UUID REFERENCES public.projects(id) ON DELETE SET NULL,
    client_id UUID REFERENCES public.clients(id) ON DELETE SET NULL,
    recorded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_ct_type ON public.company_transactions(transaction_type);
CREATE INDEX IF NOT EXISTS idx_ct_date ON public.company_transactions(transaction_date);
CREATE INDEX IF NOT EXISTS idx_ct_category ON public.company_transactions(category);

-- -----------------------------------------------------------------------------
-- 7. SUPERVISOR_FUND_TRANSFERS (Treasury advances: NOT a construction expense)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.supervisor_fund_transfers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supervisor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    transfer_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(14, 2) NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL DEFAULT 'bank_transfer',
    reference_number TEXT,
    notes TEXT,
    transferred_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_sft_supervisor ON public.supervisor_fund_transfers(supervisor_id);
CREATE INDEX IF NOT EXISTS idx_sft_date ON public.supervisor_fund_transfers(transfer_date);

-- -----------------------------------------------------------------------------
-- 8. SUPERVISOR_EXPENSES (Actual site purchases and labor disbursements)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.supervisor_expenses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supervisor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
    project_id UUID NOT NULL REFERENCES public.projects(id) ON DELETE RESTRICT,
    expense_date DATE NOT NULL DEFAULT CURRENT_DATE,
    category TEXT NOT NULL,
    item_name TEXT NOT NULL,
    quantity NUMERIC(10, 2) DEFAULT 1.0,
    unit TEXT,
    unit_price NUMERIC(14, 2) DEFAULT 0.0,
    total_amount NUMERIC(14, 2) NOT NULL CHECK (total_amount > 0),
    supplier_name TEXT,
    receipt_url TEXT,
    notes TEXT,
    status TEXT NOT NULL DEFAULT 'submitted' CHECK (status IN ('submitted', 'verified', 'flagged', 'adjusted')),
    flag_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_se_supervisor ON public.supervisor_expenses(supervisor_id);
CREATE INDEX IF NOT EXISTS idx_se_client ON public.supervisor_expenses(client_id);
CREATE INDEX IF NOT EXISTS idx_se_project ON public.supervisor_expenses(project_id);
CREATE INDEX IF NOT EXISTS idx_se_date ON public.supervisor_expenses(expense_date);
CREATE INDEX IF NOT EXISTS idx_se_category ON public.supervisor_expenses(category);
CREATE INDEX IF NOT EXISTS idx_se_status ON public.supervisor_expenses(status);

-- -----------------------------------------------------------------------------
-- 9. SUPERVISOR_FUND_RETURNS (Unspent cash returned to company treasury)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.supervisor_fund_returns (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supervisor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    return_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(14, 2) NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL DEFAULT 'bank_transfer',
    reference_number TEXT,
    notes TEXT,
    received_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_sfr_supervisor ON public.supervisor_fund_returns(supervisor_id);
CREATE INDEX IF NOT EXISTS idx_sfr_date ON public.supervisor_fund_returns(return_date);

-- -----------------------------------------------------------------------------
-- 10. SUPERVISOR_FUND_ADJUSTMENTS (Reconciliation adjustments)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.supervisor_fund_adjustments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supervisor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    adjustment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(14, 2) NOT NULL, -- can be positive (credit) or negative (debit)
    reason TEXT NOT NULL,
    adjusted_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_sfa_supervisor ON public.supervisor_fund_adjustments(supervisor_id);
CREATE INDEX IF NOT EXISTS idx_sfa_date ON public.supervisor_fund_adjustments(adjustment_date);

-- -----------------------------------------------------------------------------
-- 11. PLANNING_DESIGN_COSTS (Isolated architectural & engineering fees)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.planning_design_costs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
    project_id UUID NOT NULL REFERENCES public.projects(id) ON DELETE RESTRICT,
    cost_date DATE NOT NULL DEFAULT CURRENT_DATE,
    category TEXT NOT NULL CHECK (category IN ('planning_fee', 'architectural_design', 'structural_design', 'consultation', 'sanction_approval', 'other')),
    amount NUMERIC(14, 2) NOT NULL CHECK (amount > 0),
    payment_status TEXT NOT NULL DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'partially_paid')),
    notes TEXT,
    recorded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())

    
);

CREATE INDEX IF NOT EXISTS idx_pdc_client ON public.planning_design_costs(client_id);
CREATE INDEX IF NOT EXISTS idx_pdc_project ON public.planning_design_costs(project_id);

-- -----------------------------------------------------------------------------
-- 12. EXPENSE_CATEGORIES
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.expense_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    type TEXT NOT NULL CHECK (type IN ('construction', 'company', 'planning_design')),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_ec_type ON public.expense_categories(type);

-- -----------------------------------------------------------------------------
-- 13. ATTACHMENTS (Receipt images and documents)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.attachments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    file_name TEXT NOT NULL,
    file_url TEXT NOT NULL,
    file_size INTEGER,
    mime_type TEXT,
    uploaded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_attachments_entity ON public.attachments(entity_type, entity_id);

-- -----------------------------------------------------------------------------
-- 14. AUDIT_LOGS
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    table_name TEXT NOT NULL,
    record_id UUID NOT NULL,
    action TEXT NOT NULL,
    old_data JSONB,
    new_data JSONB,
    performed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_al_table ON public.audit_logs(table_name);
CREATE INDEX IF NOT EXISTS idx_al_record ON public.audit_logs(record_id);
CREATE INDEX IF NOT EXISTS idx_al_time ON public.audit_logs(timestamp);

-- =============================================================================
-- DATABASE VIEWS
-- =============================================================================

-- View 1: Supervisor Fund Ledger Summary
CREATE OR REPLACE VIEW public.v_supervisor_fund_balances AS
SELECT
    p.id AS supervisor_id,
    p.full_name AS supervisor_name,
    p.employee_code,
    p.is_active,
    COALESCE(t.total_transfers, 0.00) AS total_transfers,
    COALESCE(e.total_expenses, 0.00) AS total_expenses,
    COALESCE(r.total_returns, 0.00) AS total_returns,
    COALESCE(a.total_adjustments, 0.00) AS total_adjustments,
    (
        COALESCE(t.total_transfers, 0.00)
        - COALESCE(e.total_expenses, 0.00)
        - COALESCE(r.total_returns, 0.00)
        + COALESCE(a.total_adjustments, 0.00)
    ) AS current_balance,
    (
        (COALESCE(t.total_transfers, 0.00)
        - COALESCE(e.total_expenses, 0.00)
        - COALESCE(r.total_returns, 0.00)
        + COALESCE(a.total_adjustments, 0.00)) < 0
    ) AS is_negative
FROM public.profiles p
LEFT JOIN (
    SELECT supervisor_id, SUM(amount) AS total_transfers
    FROM public.supervisor_fund_transfers
    GROUP BY supervisor_id
) t ON t.supervisor_id = p.id
LEFT JOIN (
    SELECT supervisor_id, SUM(total_amount) AS total_expenses
    FROM public.supervisor_expenses
    WHERE status <> 'flagged'
    GROUP BY supervisor_id
) e ON e.supervisor_id = p.id
LEFT JOIN (
    SELECT supervisor_id, SUM(amount) AS total_returns
    FROM public.supervisor_fund_returns
    GROUP BY supervisor_id
) r ON r.supervisor_id = p.id
LEFT JOIN (
    SELECT supervisor_id, SUM(amount) AS total_adjustments
    FROM public.supervisor_fund_adjustments
    GROUP BY supervisor_id
) a ON a.supervisor_id = p.id
WHERE p.role = 'supervisor';

-- View 2: Project Financial Overview
CREATE OR REPLACE VIEW public.v_project_financial_overview AS
SELECT
    pr.id AS project_id,
    pr.name AS project_name,
    pr.client_id,
    cl.name AS client_name,
    pr.status,
    pr.agreed_construction_cost,
    pr.planning_designing_charges,
    pr.other_charges,
    COALESCE(pay.total_payments_received, 0.00) AS total_payments_received,
    COALESCE(exp.total_construction_expenses, 0.00) AS total_construction_expenses,
    COALESCE(plan.total_planning_costs, 0.00) AS total_planning_costs,
    -- Construction cost balance
    (pr.agreed_construction_cost - COALESCE(exp.total_construction_expenses, 0.00)) AS construction_cost_balance,
    -- Target profit is 15% of agreed construction cost ONLY
    ROUND((pr.agreed_construction_cost * 0.15), 2) AS target_profit_15_percent,
    -- Construction amount including target profit
    ROUND((pr.agreed_construction_cost * 1.15), 2) AS construction_amount_with_target_profit,
    -- Realized cash margin
    (COALESCE(pay.total_payments_received, 0.00) - COALESCE(exp.total_construction_expenses, 0.00)) AS realized_construction_cash_margin,
    -- Outstanding receivable
    GREATEST(0.00, pr.agreed_construction_cost - COALESCE(pay.total_payments_received, 0.00)) AS outstanding_receivable
FROM public.projects pr
JOIN public.clients cl ON cl.id = pr.client_id
LEFT JOIN (
    SELECT project_id, SUM(amount) AS total_payments_received
    FROM public.client_payments
    WHERE project_id IS NOT NULL
    GROUP BY project_id
) pay ON pay.project_id = pr.id
LEFT JOIN (
    SELECT project_id, SUM(total_amount) AS total_construction_expenses
    FROM public.supervisor_expenses
    WHERE status <> 'flagged'
    GROUP BY project_id
) exp ON exp.project_id = pr.id
LEFT JOIN (
    SELECT project_id, SUM(amount) AS total_planning_costs
    FROM public.planning_design_costs
    GROUP BY project_id
) plan ON plan.project_id = pr.id;

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) & HELPER FUNCTIONS
-- =============================================================================

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid() AND role = 'admin' AND is_active = TRUE
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_supervisors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.client_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supervisor_fund_transfers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supervisor_expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supervisor_fund_returns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supervisor_fund_adjustments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.planning_design_costs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expense_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
DROP POLICY IF EXISTS "Profiles read access" ON public.profiles;
CREATE POLICY "Profiles read access" ON public.profiles
    FOR SELECT TO authenticated USING (TRUE);

DROP POLICY IF EXISTS "Admin write access to profiles" ON public.profiles;
CREATE POLICY "Admin write access to profiles" ON public.profiles
    FOR ALL TO authenticated USING (public.is_admin());

-- Expense Categories Policies
DROP POLICY IF EXISTS "Categories read access" ON public.expense_categories;
CREATE POLICY "Categories read access" ON public.expense_categories
    FOR SELECT TO authenticated USING (TRUE);

DROP POLICY IF EXISTS "Admin categories management" ON public.expense_categories;
CREATE POLICY "Admin categories management" ON public.expense_categories
    FOR ALL TO authenticated USING (public.is_admin());

-- Clients Policies
DROP POLICY IF EXISTS "Admin clients access" ON public.clients;
CREATE POLICY "Admin clients access" ON public.clients
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor clients read access" ON public.clients;
CREATE POLICY "Supervisor clients read access" ON public.clients
    FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.projects p
            JOIN public.project_supervisors ps ON ps.project_id = p.id
            WHERE p.client_id = public.clients.id AND ps.supervisor_id = auth.uid()
        )
    );

-- Projects Policies
DROP POLICY IF EXISTS "Admin projects access" ON public.projects;
CREATE POLICY "Admin projects access" ON public.projects
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor projects read access" ON public.projects;
CREATE POLICY "Supervisor projects read access" ON public.projects
    FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.project_supervisors ps
            WHERE ps.project_id = public.projects.id AND ps.supervisor_id = auth.uid()
        )
    );

-- Project Supervisors junction
DROP POLICY IF EXISTS "Admin project_supervisors access" ON public.project_supervisors;
CREATE POLICY "Admin project_supervisors access" ON public.project_supervisors
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor project_supervisors read" ON public.project_supervisors;
CREATE POLICY "Supervisor project_supervisors read" ON public.project_supervisors
    FOR SELECT TO authenticated USING (supervisor_id = auth.uid());

-- Client Payments
DROP POLICY IF EXISTS "Admin client_payments access" ON public.client_payments;
CREATE POLICY "Admin client_payments access" ON public.client_payments
    FOR ALL TO authenticated USING (public.is_admin());

-- Company Transactions
DROP POLICY IF EXISTS "Admin company_transactions access" ON public.company_transactions;
CREATE POLICY "Admin company_transactions access" ON public.company_transactions
    FOR ALL TO authenticated USING (public.is_admin());

-- Fund Transfers
DROP POLICY IF EXISTS "Admin supervisor_fund_transfers access" ON public.supervisor_fund_transfers;
CREATE POLICY "Admin supervisor_fund_transfers access" ON public.supervisor_fund_transfers
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor own fund_transfers read" ON public.supervisor_fund_transfers;
CREATE POLICY "Supervisor own fund_transfers read" ON public.supervisor_fund_transfers
    FOR SELECT TO authenticated USING (supervisor_id = auth.uid());

-- Supervisor Expenses
DROP POLICY IF EXISTS "Admin supervisor_expenses access" ON public.supervisor_expenses;
CREATE POLICY "Admin supervisor_expenses access" ON public.supervisor_expenses
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor view own expenses" ON public.supervisor_expenses;
CREATE POLICY "Supervisor view own expenses" ON public.supervisor_expenses
    FOR SELECT TO authenticated USING (supervisor_id = auth.uid());

DROP POLICY IF EXISTS "Supervisor insert own expenses" ON public.supervisor_expenses;
CREATE POLICY "Supervisor insert own expenses" ON public.supervisor_expenses
    FOR INSERT TO authenticated WITH CHECK (
        supervisor_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.project_supervisors ps
            WHERE ps.project_id = project_id AND ps.supervisor_id = auth.uid()
        )
    );

DROP POLICY IF EXISTS "Supervisor update own pending expenses" ON public.supervisor_expenses;
CREATE POLICY "Supervisor update own pending expenses" ON public.supervisor_expenses
    FOR UPDATE TO authenticated USING (supervisor_id = auth.uid() AND status = 'submitted');

-- Returns & Adjustments
DROP POLICY IF EXISTS "Admin fund_returns access" ON public.supervisor_fund_returns;
CREATE POLICY "Admin fund_returns access" ON public.supervisor_fund_returns
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor own fund_returns read" ON public.supervisor_fund_returns;
CREATE POLICY "Supervisor own fund_returns read" ON public.supervisor_fund_returns
    FOR SELECT TO authenticated USING (supervisor_id = auth.uid());

DROP POLICY IF EXISTS "Admin fund_adjustments access" ON public.supervisor_fund_adjustments;
CREATE POLICY "Admin fund_adjustments access" ON public.supervisor_fund_adjustments
    FOR ALL TO authenticated USING (public.is_admin());

DROP POLICY IF EXISTS "Supervisor own fund_adjustments read" ON public.supervisor_fund_adjustments;
CREATE POLICY "Supervisor own fund_adjustments read" ON public.supervisor_fund_adjustments
    FOR SELECT TO authenticated USING (supervisor_id = auth.uid());

-- Planning & Designing
DROP POLICY IF EXISTS "Admin planning_design access" ON public.planning_design_costs;
CREATE POLICY "Admin planning_design access" ON public.planning_design_costs
    FOR ALL TO authenticated USING (public.is_admin());

-- Attachments
DROP POLICY IF EXISTS "Attachments read access" ON public.attachments;
CREATE POLICY "Attachments read access" ON public.attachments
    FOR SELECT TO authenticated USING (TRUE);

DROP POLICY IF EXISTS "Attachments insert access" ON public.attachments;
CREATE POLICY "Attachments insert access" ON public.attachments
    FOR INSERT TO authenticated WITH CHECK (uploaded_by = auth.uid() OR public.is_admin());

-- Audit Logs
DROP POLICY IF EXISTS "Admin audit_logs access" ON public.audit_logs;
CREATE POLICY "Admin audit_logs access" ON public.audit_logs
    FOR SELECT TO authenticated USING (public.is_admin());

-- =============================================================================
-- AUTO PROFILE TRIGGER ON AUTH SIGNUPS
-- =============================================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, phone, role, employee_code, is_active)
    VALUES (
        new.id,
        new.email,
        COALESCE(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
        new.raw_user_meta_data->>'phone',
        COALESCE(new.raw_user_meta_data->>'role', 'supervisor'),
        new.raw_user_meta_data->>'employee_code',
        TRUE
    )
    ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        full_name = EXCLUDED.full_name,
        role = EXCLUDED.role,
        employee_code = EXCLUDED.employee_code;
    RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- =============================================================================
-- STORAGE BUCKET CONFIGURATION (Receipts)
-- =============================================================================
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'storage' AND table_name = 'buckets') THEN
        INSERT INTO storage.buckets (id, name, public)
        VALUES ('receipts', 'receipts', true)
        ON CONFLICT (id) DO NOTHING;
    END IF;
END $$;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'storage' AND table_name = 'objects') THEN
        DROP POLICY IF EXISTS "Public or Authenticated Read Receipts" ON storage.objects;
        CREATE POLICY "Public or Authenticated Read Receipts"
        ON storage.objects FOR SELECT TO authenticated
        USING (bucket_id = 'receipts');

        DROP POLICY IF EXISTS "Authenticated Upload Receipts" ON storage.objects;
        CREATE POLICY "Authenticated Upload Receipts"
        ON storage.objects FOR INSERT TO authenticated
        WITH CHECK (bucket_id = 'receipts');
    END IF;
END $$;
