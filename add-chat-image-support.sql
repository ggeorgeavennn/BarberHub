-- Add image_url column to chat_messages table for image attachments

ALTER TABLE chat_messages 
ADD COLUMN IF NOT EXISTS image_url TEXT;

-- Add comment to describe the column
COMMENT ON COLUMN chat_messages.image_url IS 'URL of attached image (PNG/JPG) stored in Supabase storage';
