--
-- PostgreSQL database dump
--

\restrict Pl5FOv7Gpv3CbgBeczbixPtAXgNvGU6R9ExXocdFd16WbuPvJ4QLECPiBvkT71Y

-- Dumped from database version 16.10
-- Dumped by pg_dump version 16.10

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: expense_status_enum; Type: TYPE; Schema: public; Owner: admin
--

CREATE TYPE public.expense_status_enum AS ENUM (
    'Pending',
    'Approved',
    'Rejected',
    'Paid'
);


ALTER TYPE public.expense_status_enum OWNER TO admin;

--
-- Name: expense_type_enum; Type: TYPE; Schema: public; Owner: admin
--

CREATE TYPE public.expense_type_enum AS ENUM (
    'Materials',
    'Labor',
    'Equipment',
    'Transportation',
    'Utilities',
    'Other'
);


ALTER TYPE public.expense_type_enum OWNER TO admin;

--
-- Name: photo_category_enum; Type: TYPE; Schema: public; Owner: admin
--

CREATE TYPE public.photo_category_enum AS ENUM (
    'Progress',
    'Before',
    'After',
    'Issue',
    'Equipment',
    'Workers'
);


ALTER TYPE public.photo_category_enum OWNER TO admin;

--
-- Name: site_status_enum; Type: TYPE; Schema: public; Owner: admin
--

CREATE TYPE public.site_status_enum AS ENUM (
    'Planning',
    'In Progress',
    'Completed',
    'On Hold',
    'Cancelled',
    'Deleted'
);


ALTER TYPE public.site_status_enum OWNER TO admin;

--
-- Name: user_role_enum; Type: TYPE; Schema: public; Owner: admin
--

CREATE TYPE public.user_role_enum AS ENUM (
    'CEO',
    'Secretary',
    'Foreman',
    'admin',
    'audit'
);


ALTER TYPE public.user_role_enum OWNER TO admin;

--
-- Name: worker_status_enum; Type: TYPE; Schema: public; Owner: admin
--

CREATE TYPE public.worker_status_enum AS ENUM (
    'Active',
    'Inactive',
    'On Leave',
    'Terminated'
);


ALTER TYPE public.worker_status_enum OWNER TO admin;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activity_logs; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.activity_logs (
    log_id integer NOT NULL,
    user_id integer,
    action character varying(100),
    target_type character varying(50),
    target_id integer,
    description text,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.activity_logs OWNER TO admin;

--
-- Name: activity_logs_log_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.activity_logs_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.activity_logs_log_id_seq OWNER TO admin;

--
-- Name: activity_logs_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.activity_logs_log_id_seq OWNED BY public.activity_logs.log_id;


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.audit_logs (
    log_id bigint NOT NULL,
    user_id bigint,
    username text,
    display_name text,
    action text NOT NULL,
    subject text,
    detail text,
    metadata jsonb DEFAULT '{}'::jsonb,
    ip text,
    user_agent text,
    browser text,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.audit_logs OWNER TO admin;

--
-- Name: audit_logs_log_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.audit_logs_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.audit_logs_log_id_seq OWNER TO admin;

--
-- Name: audit_logs_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.audit_logs_log_id_seq OWNED BY public.audit_logs.log_id;


--
-- Name: daily_reports; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.daily_reports (
    report_id integer NOT NULL,
    site_id integer NOT NULL,
    report_date date NOT NULL,
    weather character varying(100),
    workers_present integer DEFAULT 0,
    work_description text,
    progress_percentage numeric(5,2),
    issues text,
    materials_used text,
    equipment_used text,
    safety_incidents text,
    created_by integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT daily_reports_progress_percentage_check CHECK (((progress_percentage >= (0)::numeric) AND (progress_percentage <= (100)::numeric))),
    CONSTRAINT daily_reports_workers_present_check CHECK ((workers_present >= 0))
);


ALTER TABLE public.daily_reports OWNER TO admin;

--
-- Name: daily_reports_report_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.daily_reports_report_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.daily_reports_report_id_seq OWNER TO admin;

--
-- Name: daily_reports_report_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.daily_reports_report_id_seq OWNED BY public.daily_reports.report_id;


--
-- Name: expenses; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.expenses (
    expense_id integer NOT NULL,
    site_id integer NOT NULL,
    expense_type public.expense_type_enum NOT NULL,
    description text NOT NULL,
    amount numeric(12,2) NOT NULL,
    expense_date date NOT NULL,
    receipt_number character varying(50),
    vendor_name character varying(200),
    status public.expense_status_enum DEFAULT 'Pending'::public.expense_status_enum,
    requested_by integer NOT NULL,
    approved_by integer,
    approved_at timestamp with time zone,
    rejection_reason text,
    payment_date date,
    notes text,
    receipt_image character varying(255),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT expenses_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT expenses_approval_logic CHECK ((((status = 'Approved'::public.expense_status_enum) AND (approved_by IS NOT NULL) AND (approved_at IS NOT NULL)) OR (status <> 'Approved'::public.expense_status_enum)))
);


ALTER TABLE public.expenses OWNER TO admin;

--
-- Name: expenses_expense_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.expenses_expense_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.expenses_expense_id_seq OWNER TO admin;

--
-- Name: expenses_expense_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.expenses_expense_id_seq OWNED BY public.expenses.expense_id;


--
-- Name: photos; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.photos (
    photo_id integer NOT NULL,
    site_id integer NOT NULL,
    daily_report_id integer,
    expense_id integer,
    filename character varying(255) NOT NULL,
    original_filename character varying(255),
    file_path character varying(500) NOT NULL,
    file_size integer,
    mime_type character varying(100),
    category public.photo_category_enum DEFAULT 'Progress'::public.photo_category_enum,
    description text,
    taken_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    uploaded_by integer NOT NULL,
    latitude numeric(10,8),
    longitude numeric(11,8),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT photos_file_size_check CHECK ((file_size > 0))
);


ALTER TABLE public.photos OWNER TO admin;

--
-- Name: photos_photo_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.photos_photo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.photos_photo_id_seq OWNER TO admin;

--
-- Name: photos_photo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.photos_photo_id_seq OWNED BY public.photos.photo_id;


--
-- Name: site_progress_updates; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.site_progress_updates (
    progress_id integer NOT NULL,
    site_id integer NOT NULL,
    overall numeric(5,2) NOT NULL,
    structure numeric(5,2),
    electrical numeric(5,2),
    plumbing numeric(5,2),
    image_url text,
    updated_by integer,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.site_progress_updates OWNER TO admin;

--
-- Name: site_progress_updates_progress_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.site_progress_updates_progress_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.site_progress_updates_progress_id_seq OWNER TO admin;

--
-- Name: site_progress_updates_progress_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.site_progress_updates_progress_id_seq OWNED BY public.site_progress_updates.progress_id;


--
-- Name: site_workers; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.site_workers (
    site_worker_id integer NOT NULL,
    site_id integer NOT NULL,
    worker_id integer NOT NULL,
    end_date date,
    role_on_site character varying(100),
    daily_wage_override numeric(10,2),
    is_active boolean DEFAULT true,
    notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    assigned_at timestamp with time zone
);


ALTER TABLE public.site_workers OWNER TO admin;

--
-- Name: site_workers_site_worker_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.site_workers_site_worker_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.site_workers_site_worker_id_seq OWNER TO admin;

--
-- Name: site_workers_site_worker_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.site_workers_site_worker_id_seq OWNED BY public.site_workers.site_worker_id;


--
-- Name: sites; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.sites (
    site_id integer NOT NULL,
    site_name character varying(200) NOT NULL,
    site_address text NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    description text,
    status public.site_status_enum DEFAULT 'Planning'::public.site_status_enum,
    budget numeric(15,2) DEFAULT 0,
    latitude numeric(10,8),
    longitude numeric(11,8),
    created_by integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    image_url text,
    map_link text,
    CONSTRAINT sites_budget_positive CHECK ((budget >= (0)::numeric)),
    CONSTRAINT sites_date_check CHECK ((end_date >= start_date))
);


ALTER TABLE public.sites OWNER TO admin;

--
-- Name: sites_site_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.sites_site_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sites_site_id_seq OWNER TO admin;

--
-- Name: sites_site_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.sites_site_id_seq OWNED BY public.sites.site_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    username character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL,
    email character varying(100) NOT NULL,
    phone character varying(20),
    role public.user_role_enum NOT NULL,
    display_name character varying(100),
    first_name character varying(100),
    last_name character varying(100),
    nickname character varying(50),
    profile_picture character varying(255),
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    last_login timestamp with time zone,
    last_login_ip inet
);


ALTER TABLE public.users OWNER TO admin;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO admin;

--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: workers; Type: TABLE; Schema: public; Owner: admin
--

CREATE TABLE public.workers (
    worker_id integer NOT NULL,
    employee_code character varying(20) NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    nickname character varying(50),
    phone character varying(20),
    emergency_contact character varying(20),
    national_id character varying(13),
    address text,
    "position" character varying(100),
    daily_wage numeric(10,2),
    skill_level integer DEFAULT 1,
    status public.worker_status_enum DEFAULT 'Active'::public.worker_status_enum,
    hire_date date DEFAULT CURRENT_DATE,
    termination_date date,
    notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT workers_skill_level_range CHECK (((skill_level >= 1) AND (skill_level <= 5))),
    CONSTRAINT workers_termination_after_hire CHECK (((termination_date IS NULL) OR (termination_date >= hire_date))),
    CONSTRAINT workers_wage_positive CHECK ((daily_wage >= (0)::numeric))
);


ALTER TABLE public.workers OWNER TO admin;

--
-- Name: workers_worker_id_seq; Type: SEQUENCE; Schema: public; Owner: admin
--

CREATE SEQUENCE public.workers_worker_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workers_worker_id_seq OWNER TO admin;

--
-- Name: workers_worker_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: admin
--

ALTER SEQUENCE public.workers_worker_id_seq OWNED BY public.workers.worker_id;


--
-- Name: activity_logs log_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.activity_logs ALTER COLUMN log_id SET DEFAULT nextval('public.activity_logs_log_id_seq'::regclass);


--
-- Name: audit_logs log_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN log_id SET DEFAULT nextval('public.audit_logs_log_id_seq'::regclass);


--
-- Name: daily_reports report_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.daily_reports ALTER COLUMN report_id SET DEFAULT nextval('public.daily_reports_report_id_seq'::regclass);


--
-- Name: expenses expense_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.expenses ALTER COLUMN expense_id SET DEFAULT nextval('public.expenses_expense_id_seq'::regclass);


--
-- Name: photos photo_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.photos ALTER COLUMN photo_id SET DEFAULT nextval('public.photos_photo_id_seq'::regclass);


--
-- Name: site_progress_updates progress_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_progress_updates ALTER COLUMN progress_id SET DEFAULT nextval('public.site_progress_updates_progress_id_seq'::regclass);


--
-- Name: site_workers site_worker_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_workers ALTER COLUMN site_worker_id SET DEFAULT nextval('public.site_workers_site_worker_id_seq'::regclass);


--
-- Name: sites site_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.sites ALTER COLUMN site_id SET DEFAULT nextval('public.sites_site_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Name: workers worker_id; Type: DEFAULT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.workers ALTER COLUMN worker_id SET DEFAULT nextval('public.workers_worker_id_seq'::regclass);


--
-- Data for Name: activity_logs; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.activity_logs (log_id, user_id, action, target_type, target_id, description, created_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.audit_logs (log_id, user_id, username, display_name, action, subject, detail, metadata, ip, user_agent, browser, created_at) FROM stdin;
1	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.528132+00
2	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.540859+00
3	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.564949+00
4	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.584396+00
5	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.593278+00
6	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.597668+00
7	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.611387+00
8	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:16.624658+00
9	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:54.713002+00
10	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:47:55.993797+00
11	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=3,1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:00.323929+00
12	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK&user=3,1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:07.010681+00
13	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=3,1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:08.005981+00
14	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.317706+00
15	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.338677+00
16	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.50102+00
17	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.512711+00
18	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.526537+00
19	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.553276+00
20	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.56904+00
21	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.571179+00
22	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.578119+00
25	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:36.20187+00
23	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:35.584903+00
24	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.100.185", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.100.185	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-16 16:48:36.182456+00
26	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:52.117504+00
27	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:52.154386+00
28	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=1	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.12703+00
29	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.1459+00
30	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.17469+00
31	1	admin	\N	API_REQUEST	GET /api/sites/1	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.196505+00
32	1	admin	\N	API_REQUEST	GET /api/sites/1/progress	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.198139+00
33	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=1	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.198606+00
34	1	admin	\N	API_REQUEST	GET /api/sites/1	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.207852+00
35	1	admin	\N	API_REQUEST	GET /api/sites/1/progress	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:54.210686+00
36	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:55.112517+00
37	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:55.132219+00
38	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:56.723267+00
39	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:56.726429+00
40	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:56.738681+00
41	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:21:56.743051+00
42	1	admin	\N	API_REQUEST	GET /api/audit?page=2&limit=12	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:22:04.308242+00
43	1	admin	\N	API_REQUEST	GET /api/audit?page=3&limit=12	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:22:04.726375+00
44	1	admin	\N	API_REQUEST	GET /api/audit?page=2&limit=12	\N	{"ip": "184.22.102.197", "ua": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	184.22.102.197	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-26 14:22:06.570238+00
45	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 11:56:59.271967+00
46	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 11:56:59.316648+00
47	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 12:08:37.580912+00
48	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 12:08:37.593402+00
49	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 12:08:37.606482+00
50	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 12:08:37.612412+00
51	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 12:08:37.625326+00
52	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "171.7.120.84", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"}	171.7.120.84	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	\N	2025-11-29 12:08:37.637607+00
53	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:30:19.02344+00
54	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:30:19.033968+00
55	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:41.668034+00
56	1	admin	\N	API_REQUEST	GET /api/sites/2/progress	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:41.682229+00
57	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:41.684203+00
58	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:41.691548+00
59	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.722974+00
60	1	admin	\N	API_REQUEST	GET /api/sites/2/progress	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.72552+00
61	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.733683+00
62	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.73396+00
63	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.740797+00
64	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.744876+00
65	1	admin	\N	API_REQUEST	GET /api/sites/2/progress	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.745324+00
66	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:44.751521+00
67	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:46.322582+00
68	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:46.326214+00
69	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:46.329162+00
70	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:46.332046+00
71	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:46.336159+00
72	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:46.339802+00
73	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:31:48.139792+00
74	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:06.657007+00
75	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:06.670603+00
76	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:06.695395+00
77	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:06.704058+00
78	1	admin	\N	API_REQUEST	GET /api/sites/2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:06.708427+00
79	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:06.710951+00
80	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:07.84132+00
81	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:07.838802+00
82	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:07.876186+00
83	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:07.879273+00
84	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:07.881602+00
85	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:12.749179+00
86	1	admin	\N	API_REQUEST	GET /api/expenses?status=Pending	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:12.751718+00
87	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:12.755122+00
88	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:22.83973+00
89	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:22.854115+00
90	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:22.873498+00
91	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:22.88374+00
92	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:22.901614+00
93	1	admin	\N	API_REQUEST	GET /api/expenses	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:24.566664+00
94	1	admin	\N	API_REQUEST	GET /api/expenses/4/logs	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:24.708738+00
95	1	admin	\N	API_REQUEST	GET /api/expenses/3/logs	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:24.711561+00
98	1	admin	\N	API_REQUEST	GET /api/expenses/6/logs	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:24.72861+00
96	1	admin	\N	API_REQUEST	GET /api/expenses/1/logs	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:24.722234+00
97	1	admin	\N	API_REQUEST	GET /api/expenses/2/logs	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:24.722992+00
99	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.779687+00
100	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.787012+00
101	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.819168+00
102	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.828602+00
103	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.837347+00
104	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.842292+00
105	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.856299+00
106	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:32:50.880723+00
107	1	admin	\N	API_REQUEST	GET /api/workers?active=true	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:00.850197+00
108	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:02.975546+00
109	1	admin	\N	API_REQUEST	GET /api/workers?active=true	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:04.121154+00
110	1	admin	\N	API_REQUEST	GET /api/workers?active=true	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:04.129301+00
111	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:09.643981+00
112	1	admin	\N	API_REQUEST	GET /api/workers?active=true	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:11.262726+00
113	1	admin	\N	API_REQUEST	GET /api/workers?active=true	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:11.2658+00
114	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:36.405266+00
115	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:36.419734+00
116	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:40.190118+00
117	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:40.192122+00
118	1	admin	\N	API_REQUEST	GET /api/audit?page=2&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:45.699197+00
119	1	admin	\N	API_REQUEST	GET /api/audit?page=3&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:47.95634+00
120	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:50.362003+00
121	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:51.258635+00
122	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:51.55378+00
123	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:51.750387+00
124	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:51.916798+00
125	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:52.061837+00
126	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:57.01672+00
127	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "184.22.107.79", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	184.22.107.79	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-11-29 16:33:57.023979+00
128	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:00:35.979627+00
129	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:00:36.011843+00
130	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:00:48.587317+00
131	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:00:48.628383+00
132	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=3	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:46.447795+00
133	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=3,1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:47.656852+00
134	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:49.125254+00
135	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=3,1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:49.764746+00
136	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:50.25447+00
137	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:52.392861+00
139	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:54.004452+00
140	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:54.542099+00
141	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:55.890139+00
142	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:56.425824+00
143	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:56.941485+00
144	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK&browser=safari	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:02.657814+00
145	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK&browser=chrome	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:04.857043+00
146	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:06.899988+00
138	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:01:53.374383+00
147	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK&user=3,1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:10.004282+00
148	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK&user=1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:11.26385+00
149	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:11.746911+00
150	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&action=CREATE,UPDATE,DELETE,LOGIN,LOGOUT,UPLOAD,FEEDBACK&user=1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:12.574913+00
151	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12&user=1	\N	{"ip": "49.229.128.96", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.128.96	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:02:13.907747+00
152	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.132.151", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.132.151	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:32:54.443436+00
153	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "49.229.132.151", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.132.151	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 06:32:54.45493+00
154	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:33:46.690869+00
155	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:33:46.771445+00
156	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:40.711106+00
157	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:40.715629+00
158	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:46.28252+00
159	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:46.282407+00
160	1	admin	\N	API_REQUEST	GET /api/expenses?site_id=1	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:48.440269+00
161	1	admin	\N	API_REQUEST	GET /api/sites/1/progress	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:48.442695+00
162	1	admin	\N	API_REQUEST	GET /api/sites/1	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:48.475787+00
163	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:48.482648+00
379	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.664041+00
164	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:52.675415+00
165	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:34:52.678115+00
166	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:37:31.176835+00
167	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "49.229.205.77", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1"}	49.229.205.77	Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Brave/1 Mobile/15E148 Safari/604.1	\N	2025-12-03 06:37:31.234763+00
168	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.215.217", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.215.217	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 07:44:44.797688+00
169	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.229.215.217", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.215.217	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 07:44:44.817084+00
170	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "49.229.215.217", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.215.217	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 07:44:46.55795+00
171	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "49.229.215.217", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15"}	49.229.215.217	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15	\N	2025-12-03 07:44:46.559386+00
172	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:13.574393+00
173	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:13.645177+00
174	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:19.385181+00
175	1	admin	\N	API_REQUEST	GET /api/workers?active=true	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:21.545054+00
176	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:23.253904+00
177	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:23.328648+00
178	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:23.399556+00
179	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.230.58.10", "ua": "Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"}	49.230.58.10	Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1	\N	2025-12-04 07:30:23.416239+00
180	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:10:58.275128+00
181	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:10:58.312957+00
182	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.031061+00
183	1	admin	\N	API_REQUEST	GET /api/sites	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.0501+00
186	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.103608+00
184	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.079615+00
185	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.076636+00
187	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.119584+00
188	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=2	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.141623+00
189	1	admin	\N	API_REQUEST	GET /api/expenses/summary?site_id=6	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:02.150695+00
190	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:04.424552+00
191	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:11:04.444757+00
192	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:19:48.018003+00
193	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:19:48.039168+00
194	1	admin	\N	API_REQUEST	GET /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:19:50.82869+00
195	1	admin	\N	API_REQUEST	GET /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:19:50.842883+00
196	1	admin	\N	API_REQUEST	POST /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:35.674811+00
197	1	admin	\N	API_REQUEST	GET /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:37.014035+00
198	1	admin	\N	API_REQUEST	GET /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:37.047688+00
199	1	admin	\N	API_REQUEST	GET /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:56.97473+00
200	1	admin	\N	API_REQUEST	GET /api/users	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:56.993846+00
201	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:57.325357+00
202	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:57.345801+00
203	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:58.949414+00
204	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:20:58.960678+00
205	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:00.077617+00
206	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:00.09703+00
208	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:01.105732+00
209	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:02.402994+00
207	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:01.092782+00
210	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:02.422982+00
211	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:14.529733+00
212	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:21:14.565719+00
213	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:53.638066+00
214	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:53.673123+00
215	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:56.321322+00
216	1	admin	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:56.340885+00
217	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:56.346642+00
218	1	admin	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:56.361046+00
219	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:59.249974+00
220	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:23:59.269931+00
221	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:01.288047+00
222	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:05.359041+00
223	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:05.38166+00
224	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:05.399168+00
225	1	admin	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:05.408694+00
226	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:05.415415+00
227	1	admin	\N	API_REQUEST	GET /api/users/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:05.426512+00
228	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:17.126491+00
229	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:26:17.172724+00
230	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:30.285009+00
231	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:31.797654+00
232	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:31.819836+00
233	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:31.827208+00
234	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:31.868047+00
235	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:31.896858+00
236	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:31:31.911011+00
237	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:42:21.598799+00
238	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:42:21.618836+00
239	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:42:21.633484+00
240	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:42:21.635702+00
241	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:42:21.648611+00
242	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 11:42:21.659609+00
243	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:13:07.592912+00
244	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:13:07.607595+00
245	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:13:07.620706+00
246	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:13:07.630876+00
247	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:13:07.633057+00
248	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:13:07.648509+00
249	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:33.029452+00
250	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:33.067344+00
251	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:35.34252+00
252	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:35.358211+00
253	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:37.143864+00
254	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:37.171964+00
255	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:38.467904+00
256	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:38.48377+00
257	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:49.446546+00
258	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:50.922058+00
259	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:50.941472+00
260	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:50.946284+00
261	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:50.974663+00
262	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:50.996923+00
263	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:51.016201+00
264	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:52.320959+00
265	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:44:52.345405+00
266	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:45:33.856235+00
267	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:45:33.880251+00
268	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:16.837598+00
269	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:28.866411+00
270	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:29.796072+00
271	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:31.79374+00
272	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:31.808087+00
273	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:33.919273+00
274	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:46:33.935184+00
275	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.05521+00
276	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.076556+00
277	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.082782+00
278	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.099457+00
279	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.130974+00
280	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.151754+00
281	4	pantaree	\N	API_REQUEST	GET /api/sites/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.75114+00
282	4	pantaree	\N	API_REQUEST	GET /api/sites/1/progress	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.755939+00
283	4	pantaree	\N	API_REQUEST	GET /api/sites/1/progress	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.909925+00
284	4	pantaree	\N	API_REQUEST	GET /api/sites/1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.912484+00
285	4	pantaree	\N	API_REQUEST	GET /api/expenses?site_id=1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.923306+00
286	4	pantaree	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:51.924151+00
287	4	pantaree	\N	API_REQUEST	GET /api/expenses/summary?site_id=1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:52.093578+00
288	4	pantaree	\N	API_REQUEST	GET /api/expenses?site_id=1	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:52.084761+00
289	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:54.100733+00
294	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:55.904456+00
290	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:54.117272+00
291	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:55.881996+00
293	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:55.898292+00
292	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:47:55.886295+00
295	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:49:17.4426+00
296	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 12:49:17.470662+00
297	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:55.473282+00
298	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:55.473939+00
299	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:55.497201+00
300	4	pantaree	\N	API_REQUEST	GET /api/dashboard	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:55.50596+00
301	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:55.522337+00
302	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:55.548867+00
303	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:57.321727+00
304	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:57.327294+00
305	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:57.343324+00
306	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:08:57.355154+00
307	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:06.787855+00
308	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:06.797153+00
309	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.365545+00
310	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.367083+00
311	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.385731+00
312	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.389127+00
313	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.394024+00
314	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.401447+00
315	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.419466+00
316	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:09.433303+00
317	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.200771+00
323	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.273397+00
331	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.554158+00
318	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.204536+00
319	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.225318+00
321	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.238977+00
322	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.27056+00
326	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.508843+00
327	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.511323+00
329	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.538239+00
332	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.574605+00
333	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.869777+00
320	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.232505+00
324	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:11.290071+00
325	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.505392+00
328	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.53299+00
330	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:12.542207+00
334	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:13.507558+00
335	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:13.685103+00
336	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:13.844009+00
337	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:14.004764+00
338	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:14.158437+00
339	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:14.309527+00
340	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:14.886065+00
341	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:15.322455+00
342	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:48.824856+00
343	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:48.829507+00
344	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:50.982741+00
345	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:50.990798+00
346	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:51.01404+00
347	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:51.018855+00
348	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:51.020923+00
349	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:51.037081+00
350	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:51.050789+00
351	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:09:51.068262+00
352	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.044206+00
353	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.047988+00
354	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.044394+00
355	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.080066+00
356	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.081976+00
357	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.084631+00
358	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.103176+00
359	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:16:56.116572+00
360	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.879303+00
361	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.883711+00
362	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.880621+00
363	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.904976+00
364	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.912886+00
365	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.919473+00
366	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.954491+00
367	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:07.969802+00
368	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.052976+00
369	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.064942+00
370	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.068549+00
371	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.090104+00
372	4	pantaree	\N	API_REQUEST	GET /api/users?limit=100	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.092129+00
373	4	pantaree	\N	API_REQUEST	GET /api/audit?page=1&limit=12	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.09823+00
374	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.117407+00
375	4	pantaree	\N	API_REQUEST	GET /api/users/4	\N	{"ip": "27.145.148.23", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36"}	27.145.148.23	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	\N	2025-12-06 13:24:09.131168+00
376	1	admin	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.659075+00
380	1	admin	\N	AUDIT	GET /api/sites/1/progress	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.659858+00
378	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.65951+00
377	1	admin	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.649223+00
381	1	admin	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.715531+00
382	1	admin	\N	AUDIT	GET /api/sites/1/progress	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.738638+00
383	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.738733+00
384	1	admin	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.744446+00
385	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.747116+00
386	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.777316+00
387	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:40.799634+00
388	1	admin	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:47.880369+00
389	1	admin	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:47.908969+00
390	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 07:42:57.224447+00
391	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:57.273707+00
392	4	pantaree	\N	AUDIT	GET /api/users?limit=100	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:58.906004+00
393	4	pantaree	\N	AUDIT	GET /api/audit?page=1&limit=12	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 07:42:58.90816+00
394	4	pantaree	\N	AUDIT	GET /api/users?limit=100	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:42:58.936531+00
395	4	pantaree	\N	AUDIT	GET /api/audit?page=1&limit=12	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 07:42:58.940553+00
396	4	pantaree	\N	AUDIT	GET /api/users/4	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:45:44.097524+00
397	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:45:44.103466+00
398	4	pantaree	\N	AUDIT	GET /api/users/4	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:45:44.139363+00
399	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:45:44.16072+00
400	4	pantaree	\N	AUDIT	GET /api/users/4	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:45:44.162627+00
401	4	pantaree	\N	AUDIT	GET /api/users/4	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 07:45:44.182722+00
402	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.18472+00
403	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.228198+00
404	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.231646+00
405	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.248698+00
406	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.2571+00
408	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.273637+00
407	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.272586+00
411	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:19.984928+00
409	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:13.290785+00
410	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:19.955851+00
412	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.121984+00
415	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.156786+00
418	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.179929+00
420	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:22.399851+00
427	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.47139+00
430	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.716628+00
432	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:28.145077+00
435	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:28.16647+00
413	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.153691+00
422	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:22.419961+00
425	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.457255+00
414	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.155379+00
419	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.181127+00
421	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:22.401657+00
426	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.470482+00
431	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.71766+00
433	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:28.147138+00
434	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:28.161016+00
416	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.158644+00
417	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:21.178948+00
423	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:22.421709+00
424	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.433208+00
428	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.491007+00
429	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:26.715537+00
436	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:29.983738+00
437	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.003647+00
438	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.015724+00
439	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.01679+00
440	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.018331+00
441	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.071103+00
442	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.072582+00
443	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.082447+00
444	4	pantaree	\N	AUDIT	GET /api/expenses	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:30.756755+00
445	4	pantaree	\N	AUDIT	GET /api/expenses	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.779516+00
446	4	pantaree	\N	AUDIT	GET /api/expenses/3/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:30.804815+00
447	4	pantaree	\N	AUDIT	GET /api/expenses/1/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:30.805606+00
448	4	pantaree	\N	AUDIT	GET /api/expenses/4/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:30.806913+00
449	4	pantaree	\N	AUDIT	GET /api/expenses/2/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:30.808058+00
450	4	pantaree	\N	AUDIT	GET /api/expenses/6/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:06:30.814001+00
451	4	pantaree	\N	AUDIT	GET /api/expenses/3/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.832364+00
452	4	pantaree	\N	AUDIT	GET /api/expenses/2/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.833425+00
453	4	pantaree	\N	AUDIT	GET /api/expenses/4/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.837924+00
454	4	pantaree	\N	AUDIT	GET /api/expenses/1/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.838747+00
455	4	pantaree	\N	AUDIT	GET /api/expenses/6/logs	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:06:30.839967+00
456	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.675802+00
457	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.706674+00
458	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.748673+00
462	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.765347+00
459	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.749916+00
461	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.763919+00
460	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.751404+00
463	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:12:59.776123+00
464	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:00.841706+00
465	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:00.864864+00
466	4	pantaree	\N	AUDIT	GET /api/sites/1/progress	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.709621+00
467	4	pantaree	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.71179+00
468	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.722695+00
469	4	pantaree	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.724886+00
470	4	pantaree	\N	AUDIT	GET /api/sites/1/progress	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.732305+00
471	4	pantaree	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.733444+00
472	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.740501+00
473	4	pantaree	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:49.753787+00
474	4	pantaree	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:50.803396+00
475	4	pantaree	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:50.804944+00
476	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:50.810006+00
477	4	pantaree	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:50.827807+00
478	4	pantaree	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:50.834476+00
479	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:13:50.835902+00
480	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.239925+00
481	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.256917+00
482	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.284946+00
483	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.307025+00
484	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.31132+00
485	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.322345+00
486	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.327748+00
487	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:01.342407+00
488	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:02.58002+00
489	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:02.580867+00
490	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:02.603852+00
491	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:02.633931+00
492	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending&site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:14:08.749639+00
493	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending&site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:14:10.158463+00
494	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending&site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:14:11.616021+00
495	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:14:13.254355+00
496	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.318537+00
497	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.339395+00
498	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.390094+00
499	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.390675+00
500	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.396691+00
501	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.42207+00
502	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.42353+00
503	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:06.424792+00
504	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:19.144186+00
505	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:19.148547+00
506	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:19.162374+00
507	4	pantaree	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:19.171477+00
508	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.247212+00
509	4	pantaree	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.26727+00
510	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.297034+00
511	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.300891+00
512	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.324271+00
513	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.326213+00
514	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.327273+00
515	4	pantaree	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:27.346915+00
516	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:28.639734+00
517	4	pantaree	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:28.671101+00
518	1	admin	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 200}	\N	\N	\N	2025-12-09 08:16:34.854356+00
519	1	admin	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:34.879276+00
520	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.227815+00
521	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.251795+00
522	1	admin	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.252499+00
523	1	admin	\N	AUDIT	GET /api/sites/1/progress	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.253751+00
524	1	admin	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.257463+00
525	1	admin	\N	AUDIT	GET /api/sites/1/progress	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.279057+00
526	1	admin	\N	AUDIT	GET /api/sites/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.279621+00
527	1	admin	\N	AUDIT	GET /api/expenses?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:46.284399+00
528	1	admin	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:49.452831+00
529	1	admin	\N	AUDIT	GET /api/dashboard	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:49.472554+00
530	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.654459+00
531	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.675967+00
532	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.69127+00
533	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.691769+00
534	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.695595+00
535	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.712629+00
536	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.718975+00
537	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:52.720192+00
538	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:55.280287+00
539	1	admin	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:55.283941+00
540	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:55.309604+00
541	1	admin	\N	AUDIT	GET /api/expenses?status=Pending	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:16:55.310598+00
542	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.138128+00
543	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.158357+00
544	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.183118+00
545	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.19537+00
546	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.220458+00
547	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.22598+00
548	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.233548+00
549	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:24.250517+00
550	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:44.809761+00
551	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:17:48.579512+00
552	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.844944+00
553	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.863322+00
554	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.884209+00
555	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.900396+00
556	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.920092+00
557	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.938479+00
558	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.967148+00
559	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.974393+00
560	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.987064+00
561	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:40.995+00
562	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:41.003487+00
563	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:19:41.025146+00
564	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.03373+00
565	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.040654+00
566	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.081765+00
567	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.084073+00
568	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.099463+00
569	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.103661+00
570	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.116916+00
571	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.126098+00
572	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.142728+00
573	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.156131+00
574	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.158273+00
575	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:32:26.171131+00
576	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.418971+00
577	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.608371+00
578	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.633554+00
579	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.636411+00
580	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.659774+00
581	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.663078+00
582	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.668867+00
583	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.775093+00
584	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.786243+00
585	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.789063+00
586	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.789313+00
587	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 08:39:27.790994+00
588	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.53359+00
589	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.556273+00
590	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.698123+00
591	1	admin	\N	AUDIT	GET /api/sites	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.700193+00
592	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.751645+00
593	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.753087+00
594	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.754741+00
595	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.755681+00
596	1	admin	\N	AUDIT	GET /api/users/1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.883927+00
597	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=6	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.884545+00
598	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=1	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.885465+00
599	1	admin	\N	AUDIT	GET /api/expenses/summary?site_id=2	\N	{"ip": "49.229.134.18", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 304}	\N	\N	\N	2025-12-09 09:05:50.886293+00
600	1	admin	\N	CREATE	POST /api/workers	\N	{"workerId": 4, "employeeCode": "EMP004"}	\N	\N	\N	2025-12-14 08:23:32.254601+00
601	1	admin	\N	API_CUD	POST /api/workers	\N	{"ip": "171.7.108.104", "ua": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36", "status": 201}	\N	\N	\N	2025-12-14 08:23:32.266807+00
\.


--
-- Data for Name: daily_reports; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.daily_reports (report_id, site_id, report_date, weather, workers_present, work_description, progress_percentage, issues, materials_used, equipment_used, safety_incidents, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.expenses (expense_id, site_id, expense_type, description, amount, expense_date, receipt_number, vendor_name, status, requested_by, approved_by, approved_at, rejection_reason, payment_date, notes, receipt_image, created_at, updated_at) FROM stdin;
2	1	Materials		300000.00	2025-08-26	88882	PPPP	Approved	1	1	2025-08-26 06:33:49.022665+00	\N	\N	\N	\N	2025-08-26 06:33:38.010741+00	2025-08-26 06:33:49.022665+00
4	1	Transportation	11111	10000.00	2025-08-26	88883	PPPP	Approved	1	1	2025-08-26 06:34:50.994958+00	\N	\N	\N	\N	2025-08-26 06:34:44.742164+00	2025-08-26 06:34:50.994958+00
3	1	Equipment		198700.00	2025-08-25	88881	PPPP	Approved	1	1	2025-08-26 06:34:51.516935+00	\N	\N	\N	\N	2025-08-26 06:34:23.066525+00	2025-08-26 06:34:51.516935+00
1	1	Labor		10800.00	2025-08-16	8888	PPPP	Approved	1	1	2025-08-26 06:34:55.199242+00	\N	\N	\N	/uploads/receipts/1756118278699-868831358.JPG	2025-08-25 10:37:58.725709+00	2025-08-26 06:34:55.199242+00
5	1	Labor		10000.00	2025-08-26	888833	PPPP	Pending	1	\N	\N	\N	\N	\N	/uploads/receipts/1756193449913-661654443.JPG	2025-08-26 07:30:49.940734+00	2025-08-26 07:30:49.940734+00
6	2	Materials	ท่อ PVC	30526.32	2025-08-14	HS680814024	บริษัท ธงไชโชติ (2005)	Approved	1	1	2025-09-30 12:27:55.668956+00	\N	\N	\N	/uploads/receipts/1759235180769-666316162.jpg	2025-09-30 12:26:20.789713+00	2025-09-30 12:27:55.668956+00
\.


--
-- Data for Name: photos; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.photos (photo_id, site_id, daily_report_id, expense_id, filename, original_filename, file_path, file_size, mime_type, category, description, taken_at, uploaded_by, latitude, longitude, created_at) FROM stdin;
\.


--
-- Data for Name: site_progress_updates; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.site_progress_updates (progress_id, site_id, overall, structure, electrical, plumbing, image_url, updated_by, created_at) FROM stdin;
1	1	63.00	80.00	40.00	70.00	\N	1	2025-08-11 17:17:56.052436+00
2	2	70.00	10.00	100.00	100.00	\N	1	2025-08-15 16:36:40.856367+00
3	1	100.00	100.00	100.00	100.00	\N	1	2025-08-25 09:41:06.378598+00
4	2	0.00	\N	\N	\N	\N	1	2025-09-30 04:26:10.50982+00
5	2	0.00	\N	\N	\N	/uploads/sites/1759207587056-27686.webp	1	2025-09-30 04:46:27.422065+00
6	1	0.00	\N	\N	\N	/uploads/sites/1759234919686-460111.webp	1	2025-09-30 12:22:00.437291+00
7	1	100.00	100.00	100.00	100.00	\N	1	2025-10-03 08:27:25.636724+00
8	6	0.00	\N	\N	\N	/uploads/sites/1763310794045-17515.webp	1	2025-11-16 16:33:14.338711+00
9	6	100.00	100.00	100.00	100.00	/uploads/sites/1763311283215-17515.webp	1	2025-11-16 16:41:23.553768+00
10	1	100.00	100.00	100.00	100.00	/uploads/sites/1763311331028-LINE_ALBUM_à¸à¸µà¸¥à¸´à¸à¸±à¸_251116_1.webp	1	2025-11-16 16:42:11.237004+00
11	2	0.00	0.00	0.00	0.00	/uploads/sites/1763311369302-878397.webp	1	2025-11-16 16:42:49.582478+00
\.


--
-- Data for Name: site_workers; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.site_workers (site_worker_id, site_id, worker_id, end_date, role_on_site, daily_wage_override, is_active, notes, created_at, assigned_at) FROM stdin;
\.


--
-- Data for Name: sites; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.sites (site_id, site_name, site_address, start_date, end_date, description, status, budget, latitude, longitude, created_by, created_at, updated_at, image_url, map_link) FROM stdin;
6	โกดังพันท้ายนรสิงห์	https://maps.app.goo.gl/3vNLxcRXWqaLriZXA	2024-01-30	2025-09-29	โกดังเก็บเครื่องจักรในการทำสื่อสิ่งพิมพ์	In Progress	70000000.00	\N	\N	1	2025-09-30 12:24:43.858954+00	2025-11-16 16:41:23.561032+00	/uploads/sites/1763311283215-17515.webp	\N
1	บริษัทดีลิคัพ	หมู่ที่ 5 88/8 et Asa Phatthana Rd, Bang Khu Rat, Bang Bua Thong District, Nonthaburi 11110	2025-08-17	2025-08-17	โรงงานผลิตเยลลี่	In Progress	\N	\N	\N	1	2025-08-07 17:45:47+00	2025-11-16 16:42:11.321369+00	/uploads/sites/1763311331028-LINE_ALBUM_à¸à¸µà¸¥à¸´à¸à¸±à¸_251116_1.webp	https://www.google.com/maps/place/%E0%B8%9A%E0%B8%A3%E0%B8%B4%E0%B8%A9%E0%B8%B1%E0%B8%97+%E0%B8%94%E0%B8%B5%E0%B8%A5%E0%B8%B4%E0%B8%84%E0%B8%B1%E0%B8%9E+%E0%B8%88%E0%B8%B3%E0%B8%81%E0%B8%B1%E0%B8%94/@13.9248699,100.3438698,18z/data=!4m6!3m5!1s0x30e28dd6baf2ca49:0x6c86ff3b8e59e43c!8m2!3d13.9241262!4d100.3449293!16s%2Fg%2F1tdlr31m?entry=tts&g_ep=EgoyMDI1MDgwNi4wIPu8ASoASAFQAw%3D%3D&skid=27d113bc-d3bd-4fc2-8a7f-56e85749f6cf
2	ร้าน THARN	วงเวียนใหญ่	2025-05-31	2025-09-09	ร้านอาหาร	In Progress	10000000.00	\N	\N	1	2025-08-11 09:01:15.953917+00	2025-11-16 16:42:49.585+00	/uploads/sites/1763311369302-878397.webp	https://maps.app.goo.gl/rqTo735WsPrT4LEGA
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.users (user_id, username, password_hash, email, phone, role, display_name, first_name, last_name, nickname, profile_picture, is_active, created_at, updated_at, last_login, last_login_ip) FROM stdin;
3	admin2	$2b$10$d9ELjpL33wD7MdRePCia5OS0YtWpXM7V2jJhRRjOGwd3OTcUiUlzW	admin@vpa1.com	\N	admin	PND	System	Admin	\N	\N	t	2025-08-18 12:37:36.951223+00	2025-08-18 12:37:36.951223+00	\N	\N
1	admin	$2b$10$LQUutxeomUMufK3SR9hLJ.TAQomI9Gi6gbYcQ98D8ZsTQ/t9uIUjW	umpanjun_p@su.ac.th	0986677032	admin	Petch admin	Prompetch	umpanjun	Petch	/uploads/profiles/1756190205229-829132981.JPG	\N	2025-08-07 10:30:40.542973+00	2025-08-26 06:36:45.290908+00	\N	\N
4	pantaree	$2b$10$qqdSJ/bX.yn9XT1SjMsnEe2rlPA2mGjkg47xJxggQ4ahqBreuKkDm	pantaree.pt@gmail.com	0123456789	audit	Teab	Pantaree	Pornhansavijit	Teab	\N	t	2025-12-06 11:20:35.672616+00	2025-12-06 11:20:35.672616+00	\N	\N
\.


--
-- Data for Name: workers; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.workers (worker_id, employee_code, first_name, last_name, nickname, phone, emergency_contact, national_id, address, "position", daily_wage, skill_level, status, hire_date, termination_date, notes, created_at, updated_at) FROM stdin;
1	0001	พร้อมเพขร	อัมพันจันทร์	เพชร	0986677032	0837591627		12 ซอยเพชรเกษม 20 ถนนเพชรเกษม	IT Support	\N	1	Active	2020-08-11	\N	\N	2025-08-11 10:43:04.173232+00	2025-08-11 10:50:34.618794+00
3	EMP002	พรพรรณ	วันอาทิตย์	\N	0986677123	\N	\N	\N	General	\N	1	Inactive	2025-08-18	\N	\N	2025-08-18 12:58:57.768016+00	2025-09-30 06:21:37.205672+00
4	EMP004	Panatree	Pornhasavijit	\N	0922712886	\N	\N	\N	AUDIT	\N	1	Active	2025-12-14	\N	\N	2025-12-14 08:23:32.235112+00	2025-12-14 08:23:32.235112+00
\.


--
-- Name: activity_logs_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.activity_logs_log_id_seq', 1, false);


--
-- Name: audit_logs_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.audit_logs_log_id_seq', 601, true);


--
-- Name: daily_reports_report_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.daily_reports_report_id_seq', 1, false);


--
-- Name: expenses_expense_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.expenses_expense_id_seq', 6, true);


--
-- Name: photos_photo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.photos_photo_id_seq', 1, false);


--
-- Name: site_progress_updates_progress_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.site_progress_updates_progress_id_seq', 11, true);


--
-- Name: site_workers_site_worker_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.site_workers_site_worker_id_seq', 8, true);


--
-- Name: sites_site_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.sites_site_id_seq', 6, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.users_user_id_seq', 4, true);


--
-- Name: workers_worker_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.workers_worker_id_seq', 4, true);


--
-- Name: activity_logs activity_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_pkey PRIMARY KEY (log_id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (log_id);


--
-- Name: daily_reports daily_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.daily_reports
    ADD CONSTRAINT daily_reports_pkey PRIMARY KEY (report_id);


--
-- Name: daily_reports daily_reports_unique_site_date; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.daily_reports
    ADD CONSTRAINT daily_reports_unique_site_date UNIQUE (site_id, report_date);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (expense_id);


--
-- Name: photos photos_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_pkey PRIMARY KEY (photo_id);


--
-- Name: site_progress_updates site_progress_updates_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_progress_updates
    ADD CONSTRAINT site_progress_updates_pkey PRIMARY KEY (progress_id);


--
-- Name: site_workers site_workers_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_workers
    ADD CONSTRAINT site_workers_pkey PRIMARY KEY (site_worker_id);


--
-- Name: site_workers site_workers_unique_active; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_workers
    ADD CONSTRAINT site_workers_unique_active UNIQUE (site_id, worker_id, is_active);


--
-- Name: sites sites_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.sites
    ADD CONSTRAINT sites_pkey PRIMARY KEY (site_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: workers workers_employee_code_key; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_employee_code_key UNIQUE (employee_code);


--
-- Name: workers workers_national_id_key; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_national_id_key UNIQUE (national_id);


--
-- Name: workers workers_pkey; Type: CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_pkey PRIMARY KEY (worker_id);


--
-- Name: idx_audit_action; Type: INDEX; Schema: public; Owner: admin
--

CREATE INDEX idx_audit_action ON public.audit_logs USING btree (action);


--
-- Name: idx_audit_created_at; Type: INDEX; Schema: public; Owner: admin
--

CREATE INDEX idx_audit_created_at ON public.audit_logs USING btree (created_at DESC);


--
-- Name: idx_audit_subject; Type: INDEX; Schema: public; Owner: admin
--

CREATE INDEX idx_audit_subject ON public.audit_logs USING btree (subject text_pattern_ops);


--
-- Name: idx_audit_user_id; Type: INDEX; Schema: public; Owner: admin
--

CREATE INDEX idx_audit_user_id ON public.audit_logs USING btree (user_id);


--
-- Name: activity_logs activity_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: daily_reports daily_reports_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.daily_reports
    ADD CONSTRAINT daily_reports_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(user_id);


--
-- Name: daily_reports daily_reports_site_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.daily_reports
    ADD CONSTRAINT daily_reports_site_id_fkey FOREIGN KEY (site_id) REFERENCES public.sites(site_id) ON DELETE CASCADE;


--
-- Name: expenses expenses_approved_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_approved_by_fkey FOREIGN KEY (approved_by) REFERENCES public.users(user_id);


--
-- Name: expenses expenses_requested_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_requested_by_fkey FOREIGN KEY (requested_by) REFERENCES public.users(user_id);


--
-- Name: expenses expenses_site_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_site_id_fkey FOREIGN KEY (site_id) REFERENCES public.sites(site_id) ON DELETE CASCADE;


--
-- Name: photos photos_daily_report_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_daily_report_id_fkey FOREIGN KEY (daily_report_id) REFERENCES public.daily_reports(report_id) ON DELETE CASCADE;


--
-- Name: photos photos_expense_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_expense_id_fkey FOREIGN KEY (expense_id) REFERENCES public.expenses(expense_id) ON DELETE CASCADE;


--
-- Name: photos photos_site_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_site_id_fkey FOREIGN KEY (site_id) REFERENCES public.sites(site_id) ON DELETE CASCADE;


--
-- Name: photos photos_uploaded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES public.users(user_id);


--
-- Name: site_progress_updates site_progress_updates_site_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_progress_updates
    ADD CONSTRAINT site_progress_updates_site_id_fkey FOREIGN KEY (site_id) REFERENCES public.sites(site_id) ON DELETE CASCADE;


--
-- Name: site_progress_updates site_progress_updates_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_progress_updates
    ADD CONSTRAINT site_progress_updates_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.users(user_id);


--
-- Name: site_workers site_workers_site_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_workers
    ADD CONSTRAINT site_workers_site_id_fkey FOREIGN KEY (site_id) REFERENCES public.sites(site_id) ON DELETE CASCADE;


--
-- Name: site_workers site_workers_worker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.site_workers
    ADD CONSTRAINT site_workers_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES public.workers(worker_id) ON DELETE CASCADE;


--
-- Name: sites sites_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: admin
--

ALTER TABLE ONLY public.sites
    ADD CONSTRAINT sites_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(user_id);


--
-- PostgreSQL database dump complete
--

\unrestrict Pl5FOv7Gpv3CbgBeczbixPtAXgNvGU6R9ExXocdFd16WbuPvJ4QLECPiBvkT71Y

