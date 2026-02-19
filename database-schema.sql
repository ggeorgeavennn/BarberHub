-- BarberHub Database Schema
-- Copy and paste these commands into Supabase SQL Editor
-- Safe to run multiple times - will only create tables that don't exist

-- CUSTOMERS TABLE
-- Stores customer information
CREATE TABLE IF NOT EXISTS customers (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- APPOINTMENTS TABLE
-- Stores all appointments (both regular and walk-in)
CREATE TABLE IF NOT EXISTS appointments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_name TEXT NOT NULL,
  customer_email TEXT,
  customer_phone TEXT,
  barber_name TEXT NOT NULL,
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  service TEXT DEFAULT 'Haircut',
  price DECIMAL(10,2) DEFAULT 350.00,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
  is_walkin BOOLEAN DEFAULT FALSE,
  student_discount BOOLEAN DEFAULT FALSE,
  payment_proof TEXT,
  reference_number TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- TRANSACTIONS TABLE
-- Stores income/payment records
CREATE TABLE IF NOT EXISTS transactions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  appointment_id UUID REFERENCES appointments(id) ON DELETE CASCADE,
  barber_name TEXT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  transaction_date DATE NOT NULL,
  transaction_type TEXT DEFAULT 'income' CHECK (transaction_type IN ('income', 'expense', 'commission')),
  payment_method TEXT DEFAULT 'cash' CHECK (payment_method IN ('cash', 'gcash', 'card')),
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- FEEDBACK TABLE
-- Stores customer feedback and ratings
CREATE TABLE IF NOT EXISTS feedback (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  appointment_id UUID REFERENCES appointments(id) ON DELETE SET NULL,
  barber_name TEXT NOT NULL,
  customer_name TEXT,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  is_highlighted BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- SCHEDULE_CHANGES TABLE
-- Stores barber schedule change requests
CREATE TABLE IF NOT EXISTS schedule_changes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  barber_name TEXT NOT NULL,
  request_type TEXT CHECK (request_type IN ('schedule', 'leave')),
  current_schedule TEXT,
  requested_schedule TEXT,
  leave_type TEXT,
  start_date DATE,
  end_date DATE,
  reason TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'declined')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- OTP_CODES TABLE
-- Stores OTP codes for email verification
CREATE TABLE IF NOT EXISTS otp_codes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL,
  otp_code TEXT NOT NULL,
  purpose TEXT CHECK (purpose IN ('register', 'login')),
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
  verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_otp_email ON otp_codes(email);
CREATE INDEX IF NOT EXISTS idx_otp_expires ON otp_codes(expires_at);

-- Add is_highlighted column to feedback table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'feedback' AND column_name = 'is_highlighted'
  ) THEN
    ALTER TABLE feedback ADD COLUMN is_highlighted BOOLEAN DEFAULT FALSE;
  END IF;
END $$;

-- Add terms_accepted column to customers table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'customers' AND column_name = 'terms_accepted'
  ) THEN
    ALTER TABLE customers ADD COLUMN terms_accepted BOOLEAN DEFAULT FALSE;
  END IF;
END $$;

-- BARBERS TABLE (Create if doesn't exist, otherwise keep existing data)
CREATE TABLE IF NOT EXISTS barbers (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  username TEXT UNIQUE,
  name TEXT NOT NULL,
  email TEXT UNIQUE,
  phone TEXT,
  specialization TEXT,
  schedule TEXT DEFAULT 'Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday',
  experience_level TEXT DEFAULT 'Senior Barber',
  years_of_experience INTEGER DEFAULT 2,
  address TEXT,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add username column if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'barbers' AND column_name = 'username'
  ) THEN
    ALTER TABLE barbers ADD COLUMN username TEXT UNIQUE;
  END IF;
END $$;

-- Add age column to barbers table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'barbers' AND column_name = 'age'
  ) THEN
    ALTER TABLE barbers ADD COLUMN age INTEGER;
  END IF;
END $$;

-- Add profile_image_url column to barbers table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'barbers' AND column_name = 'profile_image_url'
  ) THEN
    ALTER TABLE barbers ADD COLUMN profile_image_url TEXT;
  END IF;
END $$;

-- Add student_id_url column to appointments table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'appointments' AND column_name = 'student_id_url'
  ) THEN
    ALTER TABLE appointments ADD COLUMN student_id_url TEXT;
  END IF;
END $$;

-- APPOINTMENT_PERSONS TABLE
-- Stores individual persons within a group booking
CREATE TABLE IF NOT EXISTS appointment_persons (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  appointment_id UUID REFERENCES appointments(id) ON DELETE CASCADE,
  person_name TEXT NOT NULL,
  barber_name TEXT NOT NULL,
  appointment_time TIME NOT NULL,
  service TEXT DEFAULT 'Haircut',
  price DECIMAL(10,2) DEFAULT 350.00,
  student_discount BOOLEAN DEFAULT FALSE,
  student_id_url TEXT,
  person_order INTEGER DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_appointment_persons_appointment_id ON appointment_persons(appointment_id);

-- Add is_group_booking column to appointments table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'appointments' AND column_name = 'is_group_booking'
  ) THEN
    ALTER TABLE appointments ADD COLUMN is_group_booking BOOLEAN DEFAULT FALSE;
  END IF;
END $$;

-- Add total_persons column to appointments table if it doesn't exist
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'appointments' AND column_name = 'total_persons'
  ) THEN
    ALTER TABLE appointments ADD COLUMN total_persons INTEGER DEFAULT 1;
  END IF;
END $$;

-- Insert sample barbers ONLY if table is empty
INSERT INTO barbers (username, name, email, phone, specialization) 
SELECT 'barber1', 'John Smith', 'barber1@barberhub.com', '09171234567', 'Classic Cuts'
WHERE NOT EXISTS (SELECT 1 FROM barbers WHERE email = 'barber1@barberhub.com');

INSERT INTO barbers (username, name, email, phone, specialization) 
SELECT 'barber2', 'Mike Johnson', 'barber2@barberhub.com', '09181234567', 'Modern Styles'
WHERE NOT EXISTS (SELECT 1 FROM barbers WHERE email = 'barber2@barberhub.com');

INSERT INTO barbers (username, name, email, phone, specialization) 
SELECT 'barber3', 'David Wilson', 'barber3@barberhub.com', '09191234567', 'Beard Specialist'
WHERE NOT EXISTS (SELECT 1 FROM barbers WHERE email = 'barber3@barberhub.com');

-- All data has been reset! Barbers/employees are preserved.

-- ============================================
-- STORAGE BUCKET SETUP - MANUAL STEPS
-- ============================================
-- The SQL for storage policies has compatibility issues.
-- Please create the bucket MANUALLY in Supabase Dashboard:
--
-- 1. Go to Supabase Dashboard > Storage (left sidebar)
-- 2. Click "New bucket"
-- 3. Bucket name: student-ids
-- 4. Toggle "Public bucket" to ON
-- 5. Click "Create bucket"
-- 6. Done! Policies are auto-created for public buckets.
--
-- This bucket is used for storing student ID images when
-- customers apply for student discounts.
-- ============================================