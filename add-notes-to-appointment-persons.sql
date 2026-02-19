-- Add notes column to appointment_persons table
-- This allows storing per-person reschedule information

ALTER TABLE appointment_persons 
ADD COLUMN IF NOT EXISTS notes TEXT;
