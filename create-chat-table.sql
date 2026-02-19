-- Create chat_messages table for customer-admin messaging

CREATE TABLE IF NOT EXISTS chat_messages (
  id BIGSERIAL PRIMARY KEY,
  customer_email TEXT NOT NULL,
  customer_name TEXT NOT NULL,
  message TEXT NOT NULL,
  sender_type TEXT NOT NULL CHECK (sender_type IN ('customer', 'admin')),
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster queries
CREATE INDEX idx_chat_messages_customer_email ON chat_messages(customer_email);
CREATE INDEX idx_chat_messages_created_at ON chat_messages(created_at DESC);
CREATE INDEX idx_chat_messages_is_read ON chat_messages(is_read) WHERE is_read = false;

-- Enable Row Level Security (RLS)
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;

-- Create policies
-- Allow customers to read their own messages
CREATE POLICY "Customers can view their own messages"
  ON chat_messages
  FOR SELECT
  USING (customer_email = current_setting('request.jwt.claims', true)::json->>'email');

-- Allow customers to insert their own messages
CREATE POLICY "Customers can send messages"
  ON chat_messages
  FOR INSERT
  WITH CHECK (sender_type = 'customer');

-- Allow admins to read all messages (you may need to adjust this based on your auth setup)
CREATE POLICY "Admins can view all messages"
  ON chat_messages
  FOR SELECT
  USING (true); -- Adjust based on your admin authentication

-- Allow admins to insert messages
CREATE POLICY "Admins can send messages"
  ON chat_messages
  FOR INSERT
  WITH CHECK (sender_type = 'admin');

-- Allow admins to update messages (mark as read)
CREATE POLICY "Admins can update messages"
  ON chat_messages
  FOR UPDATE
  USING (true)
  WITH CHECK (true);

COMMENT ON TABLE chat_messages IS 'Stores chat messages between customers and admin';
COMMENT ON COLUMN chat_messages.customer_email IS 'Email of the customer';
COMMENT ON COLUMN chat_messages.customer_name IS 'Name of the customer';
COMMENT ON COLUMN chat_messages.message IS 'The message content';
COMMENT ON COLUMN chat_messages.sender_type IS 'Who sent the message: customer or admin';
COMMENT ON COLUMN chat_messages.is_read IS 'Whether the message has been read';
COMMENT ON COLUMN chat_messages.created_at IS 'When the message was sent';
