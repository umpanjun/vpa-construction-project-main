-- Enable required PostgreSQL extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ENUMs
CREATE TYPE user_role_enum AS ENUM ('CEO', 'Secretary', 'Foreman');
CREATE TYPE site_status_enum AS ENUM ('Planning', 'In Progress', 'Completed', 'On Hold', 'Cancelled');
CREATE TYPE worker_status_enum AS ENUM ('Active', 'Inactive', 'On Leave', 'Terminated');
CREATE TYPE expense_type_enum AS ENUM ('Materials', 'Labor', 'Equipment', 'Transportation', 'Utilities', 'Other');
CREATE TYPE expense_status_enum AS ENUM ('Pending', 'Approved', 'Rejected', 'Paid');
CREATE TYPE photo_category_enum AS ENUM ('Progress', 'Before', 'After', 'Issue', 'Equipment', 'Workers');

-- Users table (ผู้ใช้แอป)
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    role user_role_enum NOT NULL,
    display_name VARCHAR(100),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    nickname VARCHAR(50),
    profile_picture VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMPTZ,
    last_login_ip INET
);

-- Sites table
CREATE TABLE sites (
    site_id SERIAL PRIMARY KEY,
    site_name VARCHAR(200) NOT NULL,
    site_address TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    description TEXT,
    status site_status_enum DEFAULT 'Planning',
    budget DECIMAL(15,2) DEFAULT 0,
    total_expenses DECIMAL(15,2) DEFAULT 0,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    created_by INTEGER NOT NULL REFERENCES users(user_id),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT sites_date_check CHECK (end_date >= start_date),
    CONSTRAINT sites_budget_positive CHECK (budget >= 0),
    CONSTRAINT sites_expenses_positive CHECK (total_expenses >= 0)
);

-- Workers table (แยกจาก users)
CREATE TABLE workers (
    worker_id SERIAL PRIMARY KEY,
    employee_code VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    nickname VARCHAR(50),
    phone VARCHAR(20),
    emergency_contact VARCHAR(20),
    national_id VARCHAR(13) UNIQUE,
    address TEXT,
    position VARCHAR(100),
    daily_wage DECIMAL(10,2),
    skill_level INTEGER DEFAULT 1,
    status worker_status_enum DEFAULT 'Active',
    hire_date DATE DEFAULT CURRENT_DATE,
    termination_date DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT workers_skill_level_range CHECK (skill_level BETWEEN 1 AND 5),
    CONSTRAINT workers_wage_positive CHECK (daily_wage >= 0),
    CONSTRAINT workers_termination_after_hire CHECK (termination_date IS NULL OR termination_date >= hire_date)
);

-- Site Workers (Many-to-Many)
CREATE TABLE site_workers (
    site_worker_id SERIAL PRIMARY KEY,
    site_id INTEGER NOT NULL REFERENCES sites(site_id) ON DELETE CASCADE,
    worker_id INTEGER NOT NULL REFERENCES workers(worker_id) ON DELETE CASCADE,
    assigned_date DATE DEFAULT CURRENT_DATE,
    end_date DATE,
    role_on_site VARCHAR(100),
    daily_wage_override DECIMAL(10,2),
    is_active BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT site_workers_unique_active UNIQUE (site_id, worker_id, is_active),
    CONSTRAINT site_workers_end_after_assigned CHECK (end_date IS NULL OR end_date >= assigned_date)
);

-- Expenses
CREATE TABLE expenses (
    expense_id SERIAL PRIMARY KEY,
    site_id INTEGER NOT NULL REFERENCES sites(site_id) ON DELETE CASCADE,
    expense_type expense_type_enum NOT NULL,
    description TEXT NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    expense_date DATE NOT NULL,
    receipt_number VARCHAR(50),
    vendor_name VARCHAR(200),
    status expense_status_enum DEFAULT 'Pending',
    requested_by INTEGER NOT NULL REFERENCES users(user_id),
    approved_by INTEGER REFERENCES users(user_id),
    approved_at TIMESTAMPTZ,
    rejection_reason TEXT,
    payment_date DATE,
    notes TEXT,
    receipt_image VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT expenses_approval_logic CHECK (
        (status = 'Approved' AND approved_by IS NOT NULL AND approved_at IS NOT NULL) OR
        (status != 'Approved')
    )
);

-- Daily Reports
CREATE TABLE daily_reports (
    report_id SERIAL PRIMARY KEY,
    site_id INTEGER NOT NULL REFERENCES sites(site_id) ON DELETE CASCADE,
    report_date DATE NOT NULL,
    weather VARCHAR(100),
    workers_present INTEGER DEFAULT 0 CHECK (workers_present >= 0),
    work_description TEXT,
    progress_percentage DECIMAL(5,2) CHECK (progress_percentage BETWEEN 0 AND 100),
    issues TEXT,
    materials_used TEXT,
    equipment_used TEXT,
    safety_incidents TEXT,
    created_by INTEGER NOT NULL REFERENCES users(user_id),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT daily_reports_unique_site_date UNIQUE (site_id, report_date)
);

-- Photos
CREATE TABLE photos (
    photo_id SERIAL PRIMARY KEY,
    site_id INTEGER NOT NULL REFERENCES sites(site_id) ON DELETE CASCADE,
    daily_report_id INTEGER REFERENCES daily_reports(report_id) ON DELETE CASCADE,
    expense_id INTEGER REFERENCES expenses(expense_id) ON DELETE CASCADE,
    filename VARCHAR(255) NOT NULL,
    original_filename VARCHAR(255),
    file_path VARCHAR(500) NOT NULL,
    file_size INTEGER CHECK (file_size > 0),
    mime_type VARCHAR(100),
    category photo_category_enum DEFAULT 'Progress',
    description TEXT,
    taken_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    uploaded_by INTEGER NOT NULL REFERENCES users(user_id),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);