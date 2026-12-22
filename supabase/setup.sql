-- Ankit Yadav portfolio - complete database setup (fresh projects only).
-- Run once in the SQL Editor of a NEW, empty Supabase project.
-- Do not run on the existing ankit-portfolio database. If tables already exist,
-- creation fails and the transaction rolls back. No contact enquiries are exported.
BEGIN;
SET LOCAL standard_conforming_strings = on;

CREATE TABLE public.tools (
  tool_name text NOT NULL,
  icon_code text NOT NULL,
  CONSTRAINT tools_icon_code_check CHECK ((icon_code ~ '^[a-z0-9_-]{1,40}$'::text)),
  CONSTRAINT tools_pkey PRIMARY KEY (tool_name),
  CONSTRAINT tools_tool_name_check CHECK (((length(TRIM(BOTH FROM tool_name)) >= 1) AND (length(TRIM(BOTH FROM tool_name)) <= 80)))
);
ALTER TABLE public.tools ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.tools FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.tools TO anon, authenticated;
CREATE POLICY "Public read tools" ON public.tools FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.tools (tool_name, icon_code) VALUES
  ('Apache Airflow', 'apacheairflow'),
  ('Docker', 'docker'),
  ('GitHub', 'github'),
  ('Microsoft Excel', 'excel'),
  ('PostgreSQL', 'postgresql'),
  ('Power BI', 'powerbi'),
  ('Python', 'python'),
  ('SQL', 'sql'),
  ('Streamlit', 'streamlit');

create table public.contact (
  id uuid primary key default gen_random_uuid(),
  full_name text not null check (length(btrim(full_name)) between 1 and 120),
  email text not null check (length(email) <= 254 and email ~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$'),
  message text check (message is null or length(message) <= 3000),
  created_at timestamptz not null default now()
);
alter table public.contact enable row level security;
revoke all on public.contact from public, anon, authenticated;
grant insert (full_name, email, message) on public.contact to anon, authenticated;
create policy "Visitors may submit contact enquiries" on public.contact for insert to anon, authenticated with check (true);

CREATE TABLE public.experience (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  company_name text NOT NULL,
  role text NOT NULL,
  start_date date NOT NULL,
  end_date date,
  employment_type text,
  location text,
  company_url text,
  logo_url text,
  CONSTRAINT experience_check CHECK (((end_date IS NULL) OR (end_date >= start_date))),
  CONSTRAINT experience_company_name_check CHECK (((char_length(btrim(company_name)) >= 1) AND (char_length(btrim(company_name)) <= 120))),
  CONSTRAINT experience_company_url_check CHECK (((company_url IS NULL) OR ((company_url ~ '^https://'::text) AND (char_length(company_url) <= 2048)))),
  CONSTRAINT experience_employment_type_check CHECK (((employment_type IS NULL) OR ((char_length(btrim(employment_type)) >= 1) AND (char_length(btrim(employment_type)) <= 60)))),
  CONSTRAINT experience_location_check CHECK (((location IS NULL) OR ((char_length(btrim(location)) >= 1) AND (char_length(btrim(location)) <= 120)))),
  CONSTRAINT experience_logo_url_check CHECK (((logo_url IS NULL) OR ((logo_url ~ '^https://'::text) AND (char_length(logo_url) <= 2048)))),
  CONSTRAINT experience_pkey PRIMARY KEY (id),
  CONSTRAINT experience_role_check CHECK (((char_length(btrim(role)) >= 1) AND (char_length(btrim(role)) <= 120)))
);
ALTER TABLE public.experience ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.experience FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.experience TO anon, authenticated;
CREATE POLICY "Public read experience" ON public.experience FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.experience (company_name, role, start_date, end_date, employment_type, location, company_url, logo_url) VALUES
  ('TopN Analytics', 'Associate Data Analyst', '2026-10-01', NULL, 'Full-time', 'Mumbai, India', 'https://www.topnanalytics.com/', 'https://www.topnanalytics.com/_next/image?url=%2Fimages%2Flogo-mark.png&w=48&q=75'),
  ('TopN Analytics', 'Data Analyst Intern', '2026-01-01', '2026-09-30', 'Internship', 'Mumbai, India', 'https://www.topnanalytics.com/', 'https://www.topnanalytics.com/_next/image?url=%2Fimages%2Flogo-mark.png&w=48&q=75');

CREATE TABLE public.projects (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  project_name text NOT NULL,
  category text,
  description text,
  tools text,
  project_url text,
  link_label text,
  sort_order integer DEFAULT 100 NOT NULL,
  CONSTRAINT projects_category_check CHECK (((category IS NULL) OR ((char_length(btrim(category)) >= 1) AND (char_length(btrim(category)) <= 100)))),
  CONSTRAINT projects_description_check CHECK (((description IS NULL) OR (char_length(description) <= 3000))),
  CONSTRAINT projects_link_label_check CHECK (((link_label IS NULL) OR ((char_length(btrim(link_label)) >= 1) AND (char_length(btrim(link_label)) <= 120)))),
  CONSTRAINT projects_pkey PRIMARY KEY (id),
  CONSTRAINT projects_project_name_check CHECK (((char_length(btrim(project_name)) >= 1) AND (char_length(btrim(project_name)) <= 160))),
  CONSTRAINT projects_project_url_check CHECK (((project_url IS NULL) OR ((project_url ~ '^https://'::text) AND (char_length(project_url) <= 2048)))),
  CONSTRAINT projects_tools_check CHECK (((tools IS NULL) OR (char_length(tools) <= 500)))
);
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.projects FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.projects TO anon, authenticated;
CREATE POLICY "Public read projects" ON public.projects FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.projects (project_name, category, description, tools, project_url, link_label, sort_order) VALUES
  ('DataSense AI', 'Interactive analytics', 'A Streamlit app for exploring CSV and Excel files, checking data quality, and creating charts and predictive models.', 'Python · Streamlit · Supabase', 'https://datasense-ai-app.streamlit.app/', 'Open DataSense AI', 10),
  ('IPL Win Probability Predictor', 'Machine learning', 'Estimates a chasing team’s chances of winning from the live match situation. Built with logistic regression and IPL data from 2008–2024.', 'Python · scikit-learn · Streamlit', 'https://github.com/ankityadav06/IPL-win-probability-predictor', 'Predictor source code', 20),
  ('IPL Analysis Dashboard', 'Business intelligence', 'An interactive dashboard for exploring IPL results by season and team, with views for toss decisions and finals.', 'Power BI · DAX', 'https://github.com/ankityadav06/POWER-BI-DASHBOARDS', 'Power BI repositories and files', 30),
  ('Pizza Sales Analysis', 'Sales analytics', 'Analyzes order volume, sales trends, and product performance to identify the busiest periods and best-selling pizzas.', 'SQL · Power BI', 'https://github.com/ankityadav06/pizza-sales-SQL', 'Pizza sales source code', 40);

CREATE TABLE public.skills (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  skill_name text NOT NULL,
  category text NOT NULL,
  icon_code text,
  sort_order integer DEFAULT 1000 NOT NULL,
  CONSTRAINT skills_category_check CHECK (((char_length(btrim(category)) >= 1) AND (char_length(btrim(category)) <= 100))),
  CONSTRAINT skills_icon_code_check CHECK (((icon_code IS NULL) OR (icon_code ~ '^[a-z0-9_-]{1,60}$'::text))),
  CONSTRAINT skills_pkey PRIMARY KEY (id),
  CONSTRAINT skills_skill_name_category_key UNIQUE (skill_name, category),
  CONSTRAINT skills_skill_name_check CHECK (((char_length(btrim(skill_name)) >= 1) AND (char_length(btrim(skill_name)) <= 100)))
);
ALTER TABLE public.skills ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.skills FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.skills TO anon, authenticated;
CREATE POLICY "Public read skills" ON public.skills FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.skills (skill_name, category, icon_code, sort_order) VALUES
  ('Python', 'Programming & databases', 'python', 110),
  ('SQL', 'Programming & databases', 'sql', 120),
  ('MySQL', 'Programming & databases', 'mysql', 130),
  ('PostgreSQL', 'Programming & databases', 'postgresql', 140),
  ('SQLite', 'Programming & databases', 'sqlite', 150),
  ('pandas', 'Programming & databases', 'pandas', 160),
  ('NumPy', 'Programming & databases', 'numpy', 170),
  ('Power BI', 'Data visualization & reporting', 'powerbi', 210),
  ('Tableau', 'Data visualization & reporting', 'tableau', 220),
  ('Looker Studio', 'Data visualization & reporting', 'lookerstudio', 230),
  ('Excel', 'Data visualization & reporting', 'excel', 240),
  ('Google Sheets', 'Data visualization & reporting', 'googlesheets', 250),
  ('Matplotlib', 'Data visualization & reporting', 'matplotlib', 260),
  ('Seaborn', 'Data visualization & reporting', 'seaborn', 270),
  ('Airflow', 'Data engineering', 'apacheairflow', 310),
  ('ETL', 'Data engineering', NULL, 320),
  ('PySpark', 'Data engineering', 'apachespark', 330),
  ('DuckDB', 'Data engineering', 'duckdb', 340),
  ('Docker', 'Data engineering', 'docker', 350),
  ('Git', 'Data engineering', 'git', 360),
  ('scikit-learn', 'Machine learning', 'scikitlearn', 410),
  ('Regression', 'Machine learning', NULL, 420),
  ('Classification', 'Machine learning', NULL, 430),
  ('Clustering', 'Machine learning', NULL, 440),
  ('Time series', 'Machine learning', NULL, 450),
  ('NLP', 'Machine learning', NULL, 460),
  ('Streamlit', 'Application development', 'streamlit', 510),
  ('Flask', 'Application development', 'flask', 520),
  ('Django', 'Application development', 'django', 530),
  ('React', 'Application development', 'react', 540),
  ('Supabase', 'Application development', 'supabase', 550),
  ('HTML', 'Application development', 'html5', 560),
  ('CSS', 'Application development', 'css3', 570),
  ('Data cleaning', 'Analytics', NULL, 610),
  ('Data validation', 'Analytics', NULL, 620),
  ('Reporting', 'Analytics', NULL, 630),
  ('Exploratory analysis', 'Analytics', NULL, 640),
  ('Dashboard development', 'Analytics', NULL, 650);

CREATE TABLE public.education (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  college_name text NOT NULL,
  university text,
  degree text NOT NULL,
  start_date date NOT NULL,
  end_date date,
  grade text,
  status text,
  logo_url text,
  website_url text,
  sort_order integer DEFAULT 100 NOT NULL,
  CONSTRAINT education_check CHECK (((end_date IS NULL) OR (end_date >= start_date))),
  CONSTRAINT education_college_name_check CHECK (((char_length(btrim(college_name)) >= 1) AND (char_length(btrim(college_name)) <= 200))),
  CONSTRAINT education_degree_check CHECK (((char_length(btrim(degree)) >= 1) AND (char_length(btrim(degree)) <= 200))),
  CONSTRAINT education_grade_check CHECK (((grade IS NULL) OR ((char_length(btrim(grade)) >= 1) AND (char_length(btrim(grade)) <= 80)))),
  CONSTRAINT education_logo_url_check CHECK (((logo_url IS NULL) OR ((logo_url ~ '^https://'::text) AND (char_length(logo_url) <= 2048)))),
  CONSTRAINT education_pkey PRIMARY KEY (id),
  CONSTRAINT education_status_check CHECK (((status IS NULL) OR ((char_length(btrim(status)) >= 1) AND (char_length(btrim(status)) <= 50)))),
  CONSTRAINT education_university_check CHECK (((university IS NULL) OR ((char_length(btrim(university)) >= 1) AND (char_length(btrim(university)) <= 200)))),
  CONSTRAINT education_website_url_check CHECK (((website_url IS NULL) OR ((website_url ~ '^https://'::text) AND (char_length(website_url) <= 2048))))
);
ALTER TABLE public.education ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.education FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.education TO anon, authenticated;
CREATE POLICY "Public read education" ON public.education FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.education (college_name, university, degree, start_date, end_date, grade, status, logo_url, website_url, sort_order) VALUES
  ('KES Shroff College', 'University of Mumbai', 'B.Sc. Data Science', '2022-06-01', '2025-03-31', 'CGPA: 9.0 / 10', 'Completed', 'https://kessc.edu.in/wp-content/uploads/2024/05/logo.png', 'https://kessc.edu.in/', 10);

CREATE TABLE public.certifications (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  certificate_name text NOT NULL,
  issuer text,
  completion_date date,
  certificate_url text,
  sort_order integer DEFAULT 100 NOT NULL,
  CONSTRAINT certifications_certificate_name_check CHECK (((char_length(btrim(certificate_name)) >= 1) AND (char_length(btrim(certificate_name)) <= 200))),
  CONSTRAINT certifications_certificate_url_check CHECK (((certificate_url IS NULL) OR ((certificate_url ~ '^https://'::text) AND (char_length(certificate_url) <= 2048)))),
  CONSTRAINT certifications_issuer_check CHECK (((issuer IS NULL) OR ((char_length(btrim(issuer)) >= 1) AND (char_length(btrim(issuer)) <= 200)))),
  CONSTRAINT certifications_pkey PRIMARY KEY (id)
);
ALTER TABLE public.certifications ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.certifications FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.certifications TO anon, authenticated;
CREATE POLICY "Public read certifications" ON public.certifications FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.certifications (certificate_name, issuer, completion_date, certificate_url, sort_order) VALUES
  ('Power BI', NULL, NULL, NULL, 10),
  ('Advanced Excel', NULL, NULL, NULL, 20),
  ('Data Analytics Using Excel', NULL, NULL, NULL, 30),
  ('Deloitte Australia Data Analytics Virtual Experience', 'Deloitte Australia · Forage', '2025-04-01', NULL, 40);

CREATE TABLE public.achievements (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  achievement_name text NOT NULL,
  rank text,
  year integer,
  achievement_url text,
  sort_order integer DEFAULT 100 NOT NULL,
  CONSTRAINT achievements_achievement_name_check CHECK (((char_length(btrim(achievement_name)) >= 1) AND (char_length(btrim(achievement_name)) <= 200))),
  CONSTRAINT achievements_achievement_url_check CHECK (((achievement_url IS NULL) OR ((achievement_url ~ '^https://'::text) AND (char_length(achievement_url) <= 2048)))),
  CONSTRAINT achievements_pkey PRIMARY KEY (id),
  CONSTRAINT achievements_rank_check CHECK (((rank IS NULL) OR ((char_length(btrim(rank)) >= 1) AND (char_length(btrim(rank)) <= 100)))),
  CONSTRAINT achievements_year_check CHECK (((year IS NULL) OR ((year >= 1900) AND (year <= 9999))))
);
ALTER TABLE public.achievements ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.achievements FROM public, anon, authenticated;
GRANT SELECT ON TABLE public.achievements TO anon, authenticated;
CREATE POLICY "Public read achievements" ON public.achievements FOR SELECT TO anon, authenticated USING (true);

INSERT INTO public.achievements (achievement_name, rank, year, achievement_url, sort_order) VALUES
  ('Dashboard Design Challenge', '1st Place', 2025, NULL, 10),
  ('FinoThon Hackathon', '2nd Runner-Up', 2024, NULL, 20),
  ('Pizza Sales Analysis', '3rd Place', 2025, NULL, 30);

COMMIT;
