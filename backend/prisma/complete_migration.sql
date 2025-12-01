-- =====================================================
-- Complete Migration Script for Recruitment System
-- PostgreSQL Database
-- =====================================================
-- This script creates the complete database schema including:
-- - All tables from the ERD
-- - All indexes (including performance optimizations)
-- - All constraints and foreign keys
-- - Partial indexes for common queries
-- =====================================================
-- Execute this script after project setup
-- Usage: psql -d your_database -f backend/prisma/complete_migration.sql
-- =====================================================

-- =====================================================
-- CANDIDATE Table
-- =====================================================
CREATE TABLE IF NOT EXISTS "Candidate" (
    id SERIAL PRIMARY KEY,
    "firstName" VARCHAR(100) NOT NULL,
    "lastName" VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for candidate
CREATE INDEX IF NOT EXISTS idx_candidate_email ON "Candidate"(email);
CREATE INDEX IF NOT EXISTS idx_candidate_name ON "Candidate"("lastName", "firstName");

-- =====================================================
-- EDUCATION Table
-- =====================================================
CREATE TABLE IF NOT EXISTS "Education" (
    id SERIAL PRIMARY KEY,
    institution VARCHAR(100) NOT NULL,
    title VARCHAR(250) NOT NULL,
    "startDate" TIMESTAMP(3) NOT NULL,
    "endDate" TIMESTAMP(3),
    "candidateId" INTEGER NOT NULL,
    CONSTRAINT fk_education_candidate FOREIGN KEY ("candidateId") REFERENCES "Candidate"(id) ON DELETE CASCADE
);

-- Indexes for education
CREATE INDEX IF NOT EXISTS idx_education_candidate_id ON "Education"("candidateId");
CREATE INDEX IF NOT EXISTS idx_education_institution ON "Education"(institution);

-- =====================================================
-- WORK_EXPERIENCE Table
-- =====================================================
CREATE TABLE IF NOT EXISTS "WorkExperience" (
    id SERIAL PRIMARY KEY,
    company VARCHAR(100) NOT NULL,
    position VARCHAR(100) NOT NULL,
    description VARCHAR(200),
    "startDate" TIMESTAMP(3) NOT NULL,
    "endDate" TIMESTAMP(3),
    "candidateId" INTEGER NOT NULL,
    CONSTRAINT fk_work_experience_candidate FOREIGN KEY ("candidateId") REFERENCES "Candidate"(id) ON DELETE CASCADE
);

-- Indexes for work_experience
CREATE INDEX IF NOT EXISTS idx_work_experience_candidate_id ON "WorkExperience"("candidateId");
CREATE INDEX IF NOT EXISTS idx_work_experience_company ON "WorkExperience"(company);
CREATE INDEX IF NOT EXISTS idx_work_experience_position ON "WorkExperience"(position);

-- =====================================================
-- RESUME Table
-- =====================================================
CREATE TABLE IF NOT EXISTS "Resume" (
    id SERIAL PRIMARY KEY,
    "filePath" VARCHAR(500) NOT NULL,
    "fileType" VARCHAR(50) NOT NULL,
    "uploadDate" TIMESTAMP(3) NOT NULL,
    "candidateId" INTEGER NOT NULL,
    CONSTRAINT fk_resume_candidate FOREIGN KEY ("candidateId") REFERENCES "Candidate"(id) ON DELETE CASCADE
);

-- Indexes for resume
CREATE INDEX IF NOT EXISTS idx_resume_candidate_id ON "Resume"("candidateId");

-- =====================================================
-- COMPANY Table
-- =====================================================
CREATE TABLE IF NOT EXISTS company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for company
CREATE INDEX IF NOT EXISTS idx_company_name ON company(name);

-- =====================================================
-- INTERVIEW_FLOW Table
-- =====================================================
CREATE TABLE IF NOT EXISTS interview_flow (
    id SERIAL PRIMARY KEY,
    description TEXT,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- INTERVIEW_TYPE Table
-- =====================================================
CREATE TABLE IF NOT EXISTS interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for interview_type
CREATE INDEX IF NOT EXISTS idx_interview_type_name ON interview_type(name);

-- =====================================================
-- EMPLOYEE Table
-- =====================================================
CREATE TABLE IF NOT EXISTS employee (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    role VARCHAR(100),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee_company FOREIGN KEY (company_id) REFERENCES company(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Indexes for employee
CREATE INDEX IF NOT EXISTS idx_employee_company_id ON employee(company_id);
CREATE INDEX IF NOT EXISTS idx_employee_email ON employee(email);
CREATE INDEX IF NOT EXISTS idx_employee_is_active ON employee(is_active);
CREATE INDEX IF NOT EXISTS idx_employee_role ON employee(role);
-- Composite indexes for optimized queries
CREATE INDEX IF NOT EXISTS idx_employee_company_active_role ON employee(company_id, is_active, role);

-- =====================================================
-- POSITION Table
-- =====================================================
CREATE TABLE IF NOT EXISTS position (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    interview_flow_id INTEGER,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    status VARCHAR(50) NOT NULL DEFAULT 'draft',
    is_visible BOOLEAN NOT NULL DEFAULT false,
    location VARCHAR(255),
    job_description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min DECIMAL(10,2),
    salary_max DECIMAL(10,2),
    employment_type VARCHAR(50),
    benefits TEXT,
    company_description TEXT,
    application_deadline TIMESTAMP(3),
    contact_info VARCHAR(255),
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_position_company FOREIGN KEY (company_id) REFERENCES company(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_position_interview_flow FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_position_salary_range CHECK (salary_min IS NULL OR salary_max IS NULL OR salary_min <= salary_max),
    CONSTRAINT chk_position_status CHECK (status IN ('draft', 'published', 'closed', 'archived'))
);

-- Indexes for position
CREATE INDEX IF NOT EXISTS idx_position_company_id ON position(company_id);
CREATE INDEX IF NOT EXISTS idx_position_interview_flow_id ON position(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_position_status ON position(status);
CREATE INDEX IF NOT EXISTS idx_position_is_visible ON position(is_visible);
CREATE INDEX IF NOT EXISTS idx_position_application_deadline ON position(application_deadline);
CREATE INDEX IF NOT EXISTS idx_position_location ON position(location);
-- Composite indexes for optimized queries
CREATE INDEX IF NOT EXISTS idx_position_status_visible_deadline ON position(status, is_visible, application_deadline);
CREATE INDEX IF NOT EXISTS idx_position_status_visible_location ON position(status, is_visible, location);
CREATE INDEX IF NOT EXISTS idx_position_status_visible_created ON position(status, is_visible, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_position_company_status_visible ON position(company_id, status, is_visible);

-- =====================================================
-- INTERVIEW_STEP Table
-- =====================================================
CREATE TABLE IF NOT EXISTS interview_step (
    id SERIAL PRIMARY KEY,
    interview_flow_id INTEGER NOT NULL,
    interview_type_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    order_index INTEGER NOT NULL,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_step_flow FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_interview_step_type FOREIGN KEY (interview_type_id) REFERENCES interview_type(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_interview_step_order CHECK (order_index >= 0)
);

-- Indexes for interview_step
CREATE INDEX IF NOT EXISTS idx_interview_step_flow_id ON interview_step(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_type_id ON interview_step(interview_type_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_order ON interview_step(interview_flow_id, order_index);

-- =====================================================
-- APPLICATION Table
-- =====================================================
CREATE TABLE IF NOT EXISTS application (
    id SERIAL PRIMARY KEY,
    position_id INTEGER NOT NULL,
    candidate_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_application_position FOREIGN KEY (position_id) REFERENCES position(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_application_candidate FOREIGN KEY (candidate_id) REFERENCES "Candidate"(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_application_status CHECK (status IN ('pending', 'reviewing', 'shortlisted', 'rejected', 'withdrawn', 'hired')),
    CONSTRAINT uk_application_position_candidate UNIQUE (position_id, candidate_id)
);

-- Indexes for application
CREATE INDEX IF NOT EXISTS idx_application_position_id ON application(position_id);
CREATE INDEX IF NOT EXISTS idx_application_candidate_id ON application(candidate_id);
CREATE INDEX IF NOT EXISTS idx_application_status ON application(status);
CREATE INDEX IF NOT EXISTS idx_application_date ON application(application_date);
-- Composite indexes for optimized queries
CREATE INDEX IF NOT EXISTS idx_application_candidate_date ON application(candidate_id, application_date);
CREATE INDEX IF NOT EXISTS idx_application_candidate_status ON application(candidate_id, status);
CREATE INDEX IF NOT EXISTS idx_application_candidate_updated ON application(candidate_id, updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_application_status_date ON application(status, application_date);
CREATE INDEX IF NOT EXISTS idx_application_status_date_updated ON application(status, application_date, updated_at);
CREATE INDEX IF NOT EXISTS idx_application_position_status_date ON application(position_id, status, application_date);
CREATE INDEX IF NOT EXISTS idx_application_position_status_updated ON application(position_id, status, updated_at);

-- =====================================================
-- INTERVIEW Table
-- =====================================================
CREATE TABLE IF NOT EXISTS interview (
    id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL,
    interview_step_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    interview_date DATE NOT NULL,
    result VARCHAR(50),
    score INTEGER,
    notes TEXT,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_application FOREIGN KEY (application_id) REFERENCES application(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_interview_step FOREIGN KEY (interview_step_id) REFERENCES interview_step(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_interview_employee FOREIGN KEY (employee_id) REFERENCES employee(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_interview_result CHECK (result IS NULL OR result IN ('pending', 'passed', 'failed', 'cancelled', 'rescheduled')),
    CONSTRAINT chk_interview_score CHECK (score IS NULL OR (score >= 0 AND score <= 100))
);

-- Indexes for interview
CREATE INDEX IF NOT EXISTS idx_interview_application_id ON interview(application_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_id ON interview(interview_step_id);
CREATE INDEX IF NOT EXISTS idx_interview_employee_id ON interview(employee_id);
CREATE INDEX IF NOT EXISTS idx_interview_date ON interview(interview_date);
CREATE INDEX IF NOT EXISTS idx_interview_result ON interview(result);
-- Composite indexes for optimized queries
CREATE INDEX IF NOT EXISTS idx_interview_date_result ON interview(interview_date, result);
CREATE INDEX IF NOT EXISTS idx_interview_app_date_result ON interview(application_id, interview_date, result);
CREATE INDEX IF NOT EXISTS idx_interview_app_date_desc ON interview(application_id, interview_date DESC);
CREATE INDEX IF NOT EXISTS idx_interview_app_score ON interview(application_id, score);
CREATE INDEX IF NOT EXISTS idx_interview_app_score_desc ON interview(application_id, score DESC);
CREATE INDEX IF NOT EXISTS idx_interview_employee_date ON interview(employee_id, interview_date);
CREATE INDEX IF NOT EXISTS idx_interview_employee_date_result ON interview(employee_id, interview_date, result);

-- =====================================================
-- Partial Indexes for Common Queries
-- =====================================================
-- Index only active applications for faster queries
CREATE INDEX IF NOT EXISTS idx_application_active ON application(candidate_id, updated_at DESC)
WHERE status IN ('pending', 'reviewing', 'shortlisted');

-- Index only published and visible positions
CREATE INDEX IF NOT EXISTS idx_position_published_visible ON position(company_id, created_at DESC)
WHERE status = 'published' AND is_visible = true;

-- Index only active employees
CREATE INDEX IF NOT EXISTS idx_employee_active ON employee(company_id, role)
WHERE is_active = true;

-- =====================================================
-- Table Comments for Documentation
-- =====================================================
COMMENT ON TABLE "Candidate" IS 'Candidates applying for positions';
COMMENT ON TABLE "Education" IS 'Education history of candidates';
COMMENT ON TABLE "WorkExperience" IS 'Work experience history of candidates';
COMMENT ON TABLE "Resume" IS 'Resume files uploaded by candidates';
COMMENT ON TABLE company IS 'Companies that offer positions';
COMMENT ON TABLE employee IS 'Employees of companies who conduct interviews';
COMMENT ON TABLE position IS 'Job positions offered by companies';
COMMENT ON TABLE interview_flow IS 'Defined interview processes';
COMMENT ON TABLE interview_step IS 'Steps within an interview flow';
COMMENT ON TABLE interview_type IS 'Types of interviews (technical, HR, etc.)';
COMMENT ON TABLE application IS 'Applications submitted by candidates for positions';
COMMENT ON TABLE interview IS 'Interview records for applications';

-- =====================================================
-- Full-Text Search Indexes (Optional)
-- =====================================================
-- Uncomment these if you need full-text search capabilities
-- You'll need to enable the extension first: CREATE EXTENSION IF NOT EXISTS pg_trgm;
-- CREATE INDEX IF NOT EXISTS idx_position_title_gin ON position USING gin(to_tsvector('spanish', title));
-- CREATE INDEX IF NOT EXISTS idx_position_description_gin ON position USING gin(to_tsvector('spanish', description));
-- CREATE INDEX IF NOT EXISTS idx_position_location_trgm ON position USING gin(location gin_trgm_ops);
-- CREATE INDEX IF NOT EXISTS idx_work_experience_company_gin ON "WorkExperience" USING gin(to_tsvector('spanish', company));
-- CREATE INDEX IF NOT EXISTS idx_education_institution_gin ON "Education" USING gin(to_tsvector('spanish', institution));

-- =====================================================
-- Migration Complete
-- =====================================================
-- All tables, indexes, constraints, and foreign keys have been created
-- The database is now ready for use
-- =====================================================

