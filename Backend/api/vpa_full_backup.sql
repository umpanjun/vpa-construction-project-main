--
-- PostgreSQL database cluster dump
--

\restrict GNwhJxU8RXHqCyDptYTr12o982LURzllvZmQAdVcaCSmoMdbWefF1kdYbshCJER

SET default_transaction_read_only = off;

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;

--
-- Roles
--

CREATE ROLE admin;
ALTER ROLE admin WITH SUPERUSER INHERIT CREATEROLE CREATEDB LOGIN REPLICATION BYPASSRLS PASSWORD 'SCRAM-SHA-256$4096:nAJzN3LtE1Q8uDNgUKd+ZA==$RslsvhS8EkqzNhl/c8yN05YBLHsDlXin0S4gkCcOgUc=:i71TMqw06yUsuxsOIGAGEx7Ds9DoK+QP7i62J/Rc+io=';

--
-- User Configurations
--








\unrestrict GNwhJxU8RXHqCyDptYTr12o982LURzllvZmQAdVcaCSmoMdbWefF1kdYbshCJER

--
-- Databases
--

--
-- Database "template1" dump
--

\connect template1

--
-- PostgreSQL database dump
--

\restrict dyUFWLIYQfV5uiVKqg2KcWtCdr2EHbGf7698L6cDEmjnRXeyyUGYlXU8J1ci0O4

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
-- PostgreSQL database dump complete
--

\unrestrict dyUFWLIYQfV5uiVKqg2KcWtCdr2EHbGf7698L6cDEmjnRXeyyUGYlXU8J1ci0O4

--
-- Database "postgres" dump
--

\connect postgres

--
-- PostgreSQL database dump
--

\restrict GfCvDzAPpG0YeKaMVZAJRry2uSlw1Ketgxv6VKdRUTMvbBB0egxVYJBOqlucomX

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
-- PostgreSQL database dump complete
--

\unrestrict GfCvDzAPpG0YeKaMVZAJRry2uSlw1Ketgxv6VKdRUTMvbBB0egxVYJBOqlucomX

--
-- Database "vpa_construction" dump
--

--
-- PostgreSQL database dump
--

\restrict PQPLW7bcZ0XOevOWtF36nXitlcMGNxqTq78bcQfbj3et1zCEufvjUekwvwIa5oi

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
-- Name: vpa_construction; Type: DATABASE; Schema: -; Owner: admin
--

CREATE DATABASE vpa_construction WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.utf8';


ALTER DATABASE vpa_construction OWNER TO admin;

\unrestrict PQPLW7bcZ0XOevOWtF36nXitlcMGNxqTq78bcQfbj3et1zCEufvjUekwvwIa5oi
\connect vpa_construction
\restrict PQPLW7bcZ0XOevOWtF36nXitlcMGNxqTq78bcQfbj3et1zCEufvjUekwvwIa5oi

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
    'admin'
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
2	ร้าน THARN	วงเวียนใหญ่	2025-05-31	2025-09-09	ร้านอาหาร	In Progress	10000000.00	\N	\N	1	2025-08-11 09:01:15.953917+00	2025-09-30 04:46:27.424212+00	/uploads/sites/1759207587056-27686.webp	https://maps.app.goo.gl/rqTo735WsPrT4LEGA
1	บริษัทดีลิคัพ	หมู่ที่ 5 88/8 et Asa Phatthana Rd, Bang Khu Rat, Bang Bua Thong District, Nonthaburi 11110	2025-08-17	2025-08-17	โรงงานผลิตเยลลี่	In Progress	\N	\N	\N	1	2025-08-07 17:45:47+00	2025-09-30 12:22:00.459865+00	/uploads/sites/1759234919686-460111.webp	https://www.google.com/maps/place/%E0%B8%9A%E0%B8%A3%E0%B8%B4%E0%B8%A9%E0%B8%B1%E0%B8%97+%E0%B8%94%E0%B8%B5%E0%B8%A5%E0%B8%B4%E0%B8%84%E0%B8%B1%E0%B8%9E+%E0%B8%88%E0%B8%B3%E0%B8%81%E0%B8%B1%E0%B8%94/@13.9248699,100.3438698,18z/data=!4m6!3m5!1s0x30e28dd6baf2ca49:0x6c86ff3b8e59e43c!8m2!3d13.9241262!4d100.3449293!16s%2Fg%2F1tdlr31m?entry=tts&g_ep=EgoyMDI1MDgwNi4wIPu8ASoASAFQAw%3D%3D&skid=27d113bc-d3bd-4fc2-8a7f-56e85749f6cf
6	โกดังพันท้ายนรสิงห์	https://maps.app.goo.gl/3vNLxcRXWqaLriZXA	2024-01-31	2025-09-30	โกดังเก็บเครื่องจักรในการทำสื่อสิ่งพิมพ์	In Progress	70000000.00	\N	\N	1	2025-09-30 12:24:43.858954+00	2025-09-30 12:24:43.858954+00	/uploads/sites/1759235083612-58583.webp	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.users (user_id, username, password_hash, email, phone, role, display_name, first_name, last_name, nickname, profile_picture, is_active, created_at, updated_at, last_login, last_login_ip) FROM stdin;
3	admin2	$2b$10$d9ELjpL33wD7MdRePCia5OS0YtWpXM7V2jJhRRjOGwd3OTcUiUlzW	admin@vpa1.com	\N	admin	PND	System	Admin	\N	\N	t	2025-08-18 12:37:36.951223+00	2025-08-18 12:37:36.951223+00	\N	\N
1	admin	$2b$10$LQUutxeomUMufK3SR9hLJ.TAQomI9Gi6gbYcQ98D8ZsTQ/t9uIUjW	umpanjun_p@su.ac.th	0986677032	admin	Petch admin	Prompetch	umpanjun	Petch	/uploads/profiles/1756190205229-829132981.JPG	\N	2025-08-07 10:30:40.542973+00	2025-08-26 06:36:45.290908+00	\N	\N
\.


--
-- Data for Name: workers; Type: TABLE DATA; Schema: public; Owner: admin
--

COPY public.workers (worker_id, employee_code, first_name, last_name, nickname, phone, emergency_contact, national_id, address, "position", daily_wage, skill_level, status, hire_date, termination_date, notes, created_at, updated_at) FROM stdin;
1	0001	พร้อมเพขร	อัมพันจันทร์	เพชร	0986677032	0837591627		12 ซอยเพชรเกษม 20 ถนนเพชรเกษม	IT Support	\N	1	Active	2020-08-11	\N	\N	2025-08-11 10:43:04.173232+00	2025-08-11 10:50:34.618794+00
3	EMP002	พรพรรณ	วันอาทิตย์	\N	0986677123	\N	\N	\N	General	\N	1	Inactive	2025-08-18	\N	\N	2025-08-18 12:58:57.768016+00	2025-09-30 06:21:37.205672+00
\.


--
-- Name: activity_logs_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.activity_logs_log_id_seq', 1, false);


--
-- Name: audit_logs_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.audit_logs_log_id_seq', 1, false);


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

SELECT pg_catalog.setval('public.site_progress_updates_progress_id_seq', 7, true);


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

SELECT pg_catalog.setval('public.users_user_id_seq', 3, true);


--
-- Name: workers_worker_id_seq; Type: SEQUENCE SET; Schema: public; Owner: admin
--

SELECT pg_catalog.setval('public.workers_worker_id_seq', 3, true);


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

\unrestrict PQPLW7bcZ0XOevOWtF36nXitlcMGNxqTq78bcQfbj3et1zCEufvjUekwvwIa5oi

--
-- PostgreSQL database cluster dump complete
--

