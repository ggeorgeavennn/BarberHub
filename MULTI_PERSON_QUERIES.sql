-- ============================================
-- MULTI-PERSON BOOKING QUERIES
-- Helpful SQL queries for managing group bookings
-- ============================================

-- ====================
-- 1. VIEW GROUP BOOKINGS
-- ====================

-- Get all group bookings with person count
SELECT 
  id,
  customer_name,
  customer_email,
  appointment_date,
  total_persons,
  price as total_price,
  status,
  created_at
FROM appointments
WHERE is_group_booking = true
ORDER BY appointment_date DESC, created_at DESC;

-- ====================
-- 2. VIEW BOOKING DETAILS
-- ====================

-- Get detailed view of a specific group booking (replace {appointment_id})
SELECT 
  a.id as appointment_id,
  a.customer_name as main_customer,
  a.customer_email,
  a.appointment_date as main_date,
  a.total_persons,
  a.price as total_price,
  a.status,
  p.person_name,
  p.barber_name,
  p.appointment_time,
  p.service,
  p.price as person_price,
  p.student_discount,
  p.person_order
FROM appointments a
LEFT JOIN appointment_persons p ON a.id = p.appointment_id
WHERE a.id = '{appointment_id}'
ORDER BY p.person_order;

-- ====================
-- 3. BARBER INCOME FROM GROUP BOOKINGS
-- ====================

-- Get total income per barber from group bookings
SELECT 
  p.barber_name,
  COUNT(DISTINCT p.appointment_id) as group_bookings_count,
  COUNT(p.id) as total_persons_served,
  SUM(p.price) as total_income
FROM appointment_persons p
JOIN appointments a ON p.appointment_id = a.id
WHERE a.is_group_booking = true
  AND a.status IN ('confirmed', 'completed')
GROUP BY p.barber_name
ORDER BY total_income DESC;

-- ====================
-- 4. BARBER INCOME BY DATE RANGE
-- ====================

-- Get barber income from group bookings in specific date range
SELECT 
  p.barber_name,
  a.appointment_date,
  COUNT(p.id) as persons_served,
  SUM(p.price) as daily_income
FROM appointment_persons p
JOIN appointments a ON p.appointment_id = a.id
WHERE a.is_group_booking = true
  AND a.status IN ('confirmed', 'completed')
  AND a.appointment_date BETWEEN '2026-01-01' AND '2026-01-31'
GROUP BY p.barber_name, a.appointment_date
ORDER BY a.appointment_date DESC, daily_income DESC;

-- ====================
-- 5. STUDENT DISCOUNTS TRACKING
-- ====================

-- Get all bookings with student discounts
SELECT 
  a.customer_name,
  a.appointment_date,
  p.person_name,
  p.service,
  p.price,
  p.student_id_url,
  a.status
FROM appointments a
JOIN appointment_persons p ON a.id = p.appointment_id
WHERE p.student_discount = true
ORDER BY a.appointment_date DESC;

-- Count total student discounts given
SELECT 
  COUNT(*) as total_student_discounts,
  SUM(50) as total_discount_amount
FROM appointment_persons
WHERE student_discount = true;

-- ====================
-- 6. PENDING GROUP BOOKINGS
-- ====================

-- Get pending group bookings that need approval
SELECT 
  a.id,
  a.customer_name,
  a.customer_email,
  a.appointment_date,
  a.total_persons,
  a.price,
  a.reference_number,
  a.created_at,
  COUNT(p.id) as persons_count
FROM appointments a
LEFT JOIN appointment_persons p ON a.id = p.appointment_id
WHERE a.is_group_booking = true
  AND a.status = 'pending'
GROUP BY a.id
ORDER BY a.created_at DESC;

-- ====================
-- 7. VERIFY TRANSACTIONS
-- ====================

-- Check if transactions match appointment_persons prices
SELECT 
  a.id as appointment_id,
  a.customer_name,
  -- Sum from appointment_persons table
  (SELECT SUM(price) FROM appointment_persons WHERE appointment_id = a.id) as persons_total,
  -- Sum from transactions table
  (SELECT SUM(amount) FROM transactions WHERE appointment_id = a.id) as transactions_total,
  -- Check if they match
  CASE 
    WHEN (SELECT SUM(price) FROM appointment_persons WHERE appointment_id = a.id) = 
         (SELECT SUM(amount) FROM transactions WHERE appointment_id = a.id)
    THEN 'MATCH ✓'
    ELSE 'MISMATCH ✗'
  END as status
FROM appointments a
WHERE a.is_group_booking = true
ORDER BY a.created_at DESC;

-- ====================
-- 8. DAILY BOOKING STATISTICS
-- ====================

-- Get daily statistics including group bookings
SELECT 
  appointment_date,
  COUNT(*) as total_bookings,
  SUM(CASE WHEN is_group_booking = true THEN 1 ELSE 0 END) as group_bookings,
  SUM(CASE WHEN is_group_booking = false THEN 1 ELSE 0 END) as single_bookings,
  SUM(total_persons) as total_persons,
  SUM(price) as total_revenue
FROM appointments
WHERE status IN ('confirmed', 'completed')
  AND appointment_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY appointment_date
ORDER BY appointment_date DESC;

-- ====================
-- 9. MOST POPULAR SERVICES IN GROUP BOOKINGS
-- ====================

-- Get service popularity in group bookings
SELECT 
  p.service,
  COUNT(*) as times_selected,
  SUM(p.price) as total_revenue,
  AVG(p.price) as avg_price,
  SUM(CASE WHEN p.student_discount = true THEN 1 ELSE 0 END) as with_student_discount
FROM appointment_persons p
JOIN appointments a ON p.appointment_id = a.id
WHERE a.is_group_booking = true
  AND a.status IN ('confirmed', 'completed')
GROUP BY p.service
ORDER BY times_selected DESC;

-- ====================
-- 10. CUSTOMER BOOKING HISTORY
-- ====================

-- Get booking history for a specific customer (replace {customer_email})
SELECT 
  a.id,
  a.appointment_date,
  a.appointment_time,
  a.is_group_booking,
  a.total_persons,
  a.price,
  a.status,
  STRING_AGG(p.person_name, ', ') as persons,
  STRING_AGG(DISTINCT p.barber_name, ', ') as barbers
FROM appointments a
LEFT JOIN appointment_persons p ON a.id = p.appointment_id
WHERE a.customer_email = '{customer_email}'
GROUP BY a.id
ORDER BY a.appointment_date DESC, a.created_at DESC;

-- ====================
-- 11. UPDATE GROUP BOOKING STATUS
-- ====================

-- Approve a pending group booking
UPDATE appointments
SET status = 'confirmed'
WHERE id = '{appointment_id}'
  AND status = 'pending';

-- Cancel a group booking
UPDATE appointments
SET status = 'cancelled'
WHERE id = '{appointment_id}';

-- ====================
-- 12. DELETE GROUP BOOKING (CASCADE)
-- ====================

-- Delete a group booking (will automatically delete related persons due to CASCADE)
DELETE FROM appointments
WHERE id = '{appointment_id}'
  AND is_group_booking = true;

-- ====================
-- 13. BARBER SCHEDULE CONFLICTS
-- ====================

-- Check for potential scheduling conflicts for a barber
SELECT 
  p1.barber_name,
  p1.appointment_time,
  a1.appointment_date,
  COUNT(*) as overlapping_appointments,
  STRING_AGG(a1.customer_name, ', ') as customers
FROM appointment_persons p1
JOIN appointments a1 ON p1.appointment_id = a1.id
WHERE a1.status IN ('pending', 'confirmed')
  AND a1.appointment_date >= CURRENT_DATE
GROUP BY p1.barber_name, p1.appointment_time, a1.appointment_date
HAVING COUNT(*) > 1
ORDER BY a1.appointment_date, p1.appointment_time;

-- ====================
-- 14. REVENUE REPORT BY BOOKING TYPE
-- ====================

-- Compare revenue from group vs single bookings
SELECT 
  CASE 
    WHEN is_group_booking = true THEN 'Group Booking'
    ELSE 'Single Booking'
  END as booking_type,
  COUNT(*) as total_bookings,
  SUM(total_persons) as total_persons,
  SUM(price) as total_revenue,
  AVG(price) as avg_booking_value,
  AVG(total_persons) as avg_persons_per_booking
FROM appointments
WHERE status IN ('confirmed', 'completed')
  AND created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY is_group_booking;

-- ====================
-- 15. EXPORT GROUP BOOKING FOR EXCEL
-- ====================

-- Format suitable for CSV export
SELECT 
  a.id as "Booking ID",
  a.customer_name as "Customer Name",
  a.customer_email as "Email",
  a.appointment_date as "Date",
  a.total_persons as "Total Persons",
  a.price as "Total Amount",
  a.status as "Status",
  p.person_name as "Person Name",
  p.barber_name as "Barber",
  p.appointment_time as "Time",
  p.service as "Service",
  p.price as "Person Price",
  CASE WHEN p.student_discount = true THEN 'Yes' ELSE 'No' END as "Student Discount",
  a.created_at as "Booking Created"
FROM appointments a
LEFT JOIN appointment_persons p ON a.id = p.appointment_id
WHERE a.is_group_booking = true
ORDER BY a.created_at DESC, p.person_order;

-- ====================
-- 16. MAINTENANCE QUERIES
-- ====================

-- Find orphaned appointment_persons (persons without parent appointment)
SELECT p.*
FROM appointment_persons p
LEFT JOIN appointments a ON p.appointment_id = a.id
WHERE a.id IS NULL;

-- Clean up orphaned records (if any)
DELETE FROM appointment_persons
WHERE appointment_id NOT IN (SELECT id FROM appointments);

-- Recalculate total persons for existing group bookings
UPDATE appointments a
SET total_persons = (
  SELECT COUNT(*) 
  FROM appointment_persons p 
  WHERE p.appointment_id = a.id
)
WHERE is_group_booking = true;

-- ====================
-- 17. ANALYTICS QUERIES
-- ====================

-- Average group size
SELECT AVG(total_persons) as avg_group_size
FROM appointments
WHERE is_group_booking = true
  AND status IN ('confirmed', 'completed');

-- Most active customer (most group bookings)
SELECT 
  customer_name,
  customer_email,
  COUNT(*) as group_bookings,
  SUM(total_persons) as total_persons_booked,
  SUM(price) as total_spent
FROM appointments
WHERE is_group_booking = true
GROUP BY customer_name, customer_email
ORDER BY group_bookings DESC
LIMIT 10;

-- Peak booking times for groups
SELECT 
  EXTRACT(HOUR FROM p.appointment_time::time) as hour_of_day,
  COUNT(*) as bookings_count
FROM appointment_persons p
JOIN appointments a ON p.appointment_id = a.id
WHERE a.is_group_booking = true
  AND a.status IN ('confirmed', 'completed')
GROUP BY hour_of_day
ORDER BY bookings_count DESC;
