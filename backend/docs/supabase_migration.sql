-- Supabase migration for HydroSmart
-- Run in Supabase SQL Editor (Database → SQL Editor)
-- Make sure you have required extensions enabled (gen_random_uuid).

-- Enable uuid generator used in schema
create extension if not exists pgcrypto;

-- ==========================
-- DEVICES
-- ==========================
CREATE TABLE IF NOT EXISTS devices (
    id BIGSERIAL PRIMARY KEY,
    device_id VARCHAR(100) UNIQUE NOT NULL,
    device_name VARCHAR(100),
    ip_address VARCHAR(50),
    location TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================
-- USERS
-- ==========================
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    firebase_uid VARCHAR(150) UNIQUE,
    email VARCHAR(150) UNIQUE NOT NULL,
    full_name VARCHAR(150),
    photo_url TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================
-- TELEMETRY
-- ==========================
CREATE TABLE IF NOT EXISTS telemetry (
    id BIGSERIAL PRIMARY KEY,

    device_id VARCHAR(100)
        REFERENCES devices(device_id)
        ON DELETE CASCADE,

    turbidity NUMERIC(6,2),
    ph NUMERIC(4,2),
    tds NUMERIC(8,2),
    temperature NUMERIC(5,2),

    sensor_timestamp TIMESTAMPTZ NOT NULL,
    received_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================
-- AI PREDICTIONS
-- ==========================
CREATE TABLE IF NOT EXISTS ai_predictions (
    id BIGSERIAL PRIMARY KEY,

    telemetry_id BIGINT
        REFERENCES telemetry(id)
        ON DELETE CASCADE,

    action VARCHAR(100),
    confidence NUMERIC(5,2),
    reason TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================
-- NOTIFICATIONS
-- ==========================
CREATE TABLE IF NOT EXISTS notifications (
    id BIGSERIAL PRIMARY KEY,

    device_id VARCHAR(100)
        REFERENCES devices(device_id)
        ON DELETE CASCADE,

    telemetry_id BIGINT
        REFERENCES telemetry(id)
        ON DELETE SET NULL,

    title VARCHAR(255),
    message TEXT,
    level VARCHAR(20),
    is_read BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================
-- INDEXES
-- ==========================
CREATE INDEX IF NOT EXISTS idx_telemetry_device ON telemetry(device_id);
CREATE INDEX IF NOT EXISTS idx_telemetry_timestamp ON telemetry(sensor_timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_prediction_telemetry ON ai_predictions(telemetry_id);
CREATE INDEX IF NOT EXISTS idx_notification_device ON notifications(device_id);

-- ==========================
-- DEFAULT DEVICE (optional)
-- ==========================
INSERT INTO devices (device_id, device_name, ip_address, location)
VALUES ('ESP32-001', 'ESP32 DevKit V1', '192.168.1.100', 'Reservoir')
ON CONFLICT (device_id) DO NOTHING;

-- ==========================
-- OPTIONAL: RLS
-- ==========================
-- Supabase biasanya punya RLS. Untuk backend dengan service role,
-- Anda bisa disable RLS sementara atau buat policy.
-- Saat ini migration ini hanya membuat tabel. Kebijakan akses
-- silakan diatur setelahnya sesuai kebutuhan security project.

