-- Simplified Supabase Database Schema for SIHASHA Healthcare
-- This schema matches the Flutter app's data model exactly
-- Handles existing objects gracefully

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Drop existing tables if they exist (in correct order due to foreign keys)
DROP TABLE IF EXISTS sync_log CASCADE;
DROP TABLE IF EXISTS patients CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Drop existing types if they exist
DROP TYPE IF EXISTS sync_status CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;

-- Create custom types
CREATE TYPE user_role AS ENUM ('asha_worker', 'phc_staff', 'admin');
CREATE TYPE sync_status AS ENUM ('pending', 'synced', 'conflict', 'error');

-- Users table for authentication and role management
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'asha_worker',
    phc_id VARCHAR(100), -- PHC identifier for PHC staff
    asha_worker_id VARCHAR(100), -- ASHA worker identifier
    full_name VARCHAR(255) NOT NULL,
    mobile VARCHAR(15),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Patients table with comprehensive health data
CREATE TABLE patients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    local_id VARCHAR(100) UNIQUE, -- Local SQLite ID for sync reference
    
    -- Basic Information
    name VARCHAR(255) NOT NULL,
    age INTEGER NOT NULL,
    gender VARCHAR(10) NOT NULL,
    mobile VARCHAR(15),
    
    -- Address Information (stored as JSON)
    address JSONB NOT NULL DEFAULT '{}',
    
    -- Family Details (stored as JSON)
    family_details JSONB DEFAULT '{}',
    
    -- Socio-economic Information
    occupation VARCHAR(100),
    income_level VARCHAR(50),
    education_level VARCHAR(50),
    
    -- Health Information (stored as JSON) - matches Flutter app
    health_details JSONB DEFAULT '{}',
    
    -- Maternal/Child Health (stored as JSON)
    maternal_child JSONB DEFAULT '{}',
    
    -- Emergency Contact
    emergency_contact JSONB DEFAULT '{}',
    
    -- System Fields
    created_by UUID REFERENCES users(id),
    phc_id VARCHAR(100), -- PHC identifier
    sync_status sync_status DEFAULT 'pending',
    last_sync_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Sync log table to track synchronization events
CREATE TABLE sync_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id),
    patient_id UUID REFERENCES patients(id),
    action VARCHAR(50) NOT NULL, -- 'create', 'update', 'delete'
    sync_status sync_status NOT NULL,
    error_message TEXT,
    sync_timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for better performance
CREATE INDEX idx_patients_created_by ON patients(created_by);
CREATE INDEX idx_patients_phc_id ON patients(phc_id);
CREATE INDEX idx_patients_sync_status ON patients(sync_status);
CREATE INDEX idx_patients_created_at ON patients(created_at);
CREATE INDEX idx_patients_updated_at ON patients(updated_at);

-- Simple indexes for JSON fields
CREATE INDEX idx_patients_address_village ON patients USING BTREE ((address->>'village'));
CREATE INDEX idx_patients_health_diseases ON patients USING GIN ((health_details->'existing_diseases'));
CREATE INDEX idx_patients_maternal_pregnant ON patients USING BTREE ((maternal_child->>'is_pregnant'));

-- Row Level Security (RLS) policies
ALTER TABLE patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE sync_log ENABLE ROW LEVEL SECURITY;

-- Policy for ASHA Workers: Can only access their own patients
CREATE POLICY asha_worker_patients_policy ON patients
    FOR ALL TO authenticated
    USING (
        created_by = auth.uid() AND 
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = auth.uid() 
            AND users.role = 'asha_worker'
        )
    );

-- Policy for PHC Staff: Can access all patients in their PHC
CREATE POLICY phc_staff_patients_policy ON patients
    FOR ALL TO authenticated
    USING (
        phc_id = (
            SELECT phc_id FROM users 
            WHERE users.id = auth.uid() 
            AND users.role = 'phc_staff'
        )
    );

-- Policy for Admin: Full access
CREATE POLICY admin_patients_policy ON patients
    FOR ALL TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = auth.uid() 
            AND users.role = 'admin'
        )
    );

-- Functions for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for automatic timestamp updates
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_patients_updated_at BEFORE UPDATE ON patients
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Sample data for testing (optional)
INSERT INTO users (email, password_hash, role, full_name, mobile, asha_worker_id) VALUES
('asha1@example.com', '$2a$10$example_hash', 'asha_worker', 'Priya Sharma', '9876543210', 'ASHA001'),
('phc1@example.com', '$2a$10$example_hash', 'phc_staff', 'Dr. Rajesh Kumar', '9876543211', NULL),
('admin@example.com', '$2a$10$example_hash', 'admin', 'Admin User', '9876543212', NULL);