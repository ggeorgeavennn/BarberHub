-- Add addons column to appointment_persons table
-- This allows storing additional services (Eyebrow Shaving, Hair Art) for each person

ALTER TABLE appointment_persons 
ADD COLUMN IF NOT EXISTS addons TEXT[] DEFAULT '{}';

-- Update the column comment
COMMENT ON COLUMN appointment_persons.addons IS 'Array of additional services (e.g., Eyebrow Shaving, Hair Art)';
