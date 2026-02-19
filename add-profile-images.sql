-- Add profile_image_url column to barbers table
-- Run this in your Supabase SQL Editor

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

-- ============================================
-- STORAGE BUCKET SETUP - MANUAL STEPS
-- ============================================
-- Please create the storage bucket MANUALLY in Supabase Dashboard:
--
-- 1. Go to Supabase Dashboard > Storage (left sidebar)
-- 2. Click "New bucket"
-- 3. Bucket name: barber-profiles
-- 4. Toggle "Public bucket" to ON
-- 5. Click "Create bucket"
-- 6. Done! This bucket will store barber profile images.
-- ============================================
