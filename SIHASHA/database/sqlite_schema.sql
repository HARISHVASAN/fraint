-- SQLite Schema for Offline Storage
-- This file contains the SQL schema for the local SQLite database

-- Patients table for offline storage
CREATE TABLE patients (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    local_id TEXT UNIQUE NOT NULL, -- Local UUID for sync reference
    supabase_id TEXT, -- Supabase UUID (null until synced)
    
    -- Basic Information
    name TEXT NOT NULL,
    age INTEGER NOT NULL,
    gender TEXT NOT NULL,
    mobile TEXT,
    
    -- Address Information (stored as JSON string)
    address TEXT NOT NULL DEFAULT '{}',
    
    -- Family Details (stored as JSON string)
    family_details TEXT DEFAULT '{}',
    
    -- Socio-economic Information
    occupation TEXT,
    income_level TEXT,
    education_level TEXT,
    
    -- Health Information (stored as JSON string)
    health_details TEXT DEFAULT '{}',
    
    -- Maternal/Child Health (stored as JSON string)
    maternal_child TEXT DEFAULT '{}',
    
    -- Emergency Contact (stored as JSON string)
    emergency_contact TEXT DEFAULT '{}',
    
    -- System Fields
    created_by TEXT, -- User ID
    phc_id TEXT, -- PHC identifier
    sync_status INTEGER DEFAULT 0, -- 0 = not synced, 1 = synced, 2 = conflict, 3 = error
    last_sync_at TEXT, -- ISO timestamp string
    created_at TEXT NOT NULL, -- ISO timestamp string
    updated_at TEXT NOT NULL -- ISO timestamp string
);

-- Sync queue table for managing sync operations
CREATE TABLE sync_queue (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER NOT NULL,
    operation TEXT NOT NULL, -- 'create', 'update', 'delete'
    data TEXT, -- JSON data for the operation
    retry_count INTEGER DEFAULT 0,
    max_retries INTEGER DEFAULT 3,
    created_at TEXT NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients (id) ON DELETE CASCADE
);

-- Sync log table for tracking sync history
CREATE TABLE sync_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER NOT NULL,
    operation TEXT NOT NULL,
    status TEXT NOT NULL, -- 'success', 'error', 'conflict'
    error_message TEXT,
    sync_timestamp TEXT NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients (id) ON DELETE CASCADE
);

-- Indexes for better performance
CREATE INDEX idx_patients_sync_status ON patients(sync_status);
CREATE INDEX idx_patients_created_at ON patients(created_at);
CREATE INDEX idx_patients_updated_at ON patients(updated_at);
CREATE INDEX idx_patients_local_id ON patients(local_id);
CREATE INDEX idx_patients_supabase_id ON patients(supabase_id);

CREATE INDEX idx_sync_queue_created_at ON sync_queue(created_at);
CREATE INDEX idx_sync_log_sync_timestamp ON sync_log(sync_timestamp);

-- Views for easier querying
CREATE VIEW pending_sync_patients AS
SELECT * FROM patients WHERE sync_status = 0;

CREATE VIEW synced_patients AS
SELECT * FROM patients WHERE sync_status = 1;

CREATE VIEW conflict_patients AS
SELECT * FROM patients WHERE sync_status = 2;

CREATE VIEW error_patients AS
SELECT * FROM patients WHERE sync_status = 3;



