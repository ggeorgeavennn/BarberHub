// Supabase Configuration
// This file connects your BarberHub application to your Supabase database

const SUPABASE_URL = 'https://lmrtehuonbvmjphkmkqn.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxtcnRlaHVvbmJ2bWpwaGtta3FuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ2MjgwNjEsImV4cCI6MjA4MDIwNDA2MX0.Uq1PpoDlfsxv7kiJr6eeWmtiSZRIAjVEr9qMbwctGfg';

// Initialize Supabase client
const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
