-- ============================================================================
-- PROJECT: Airbnb Accommodation Booking Data Mart (DLBDSPBDM01)
-- PHASE 2: Direct Dummy Data Population Script (DML - Minimum 20 Rows per Table)
-- ============================================================================

USE airbnb_datamart;

-- 1. USER (60 rows: IDs 1..20 Guests, 21..40 Hosts, 41..60 Admins)
INSERT INTO USER (referred_by_user_id, email, password_hash, first_name, last_name, phone_number, profile_photo_url, bio, created_at)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 60
)
SELECT
    NULL,
    CONCAT('user', n, '@airbnb-datamart.test'),
    SHA2(CONCAT('PassWord#', n), 256),
    ELT(((n - 1) MOD 10) + 1, 'Liam','Emma','Noah','Olivia','Ethan','Sophia','Lucas','Mia','Mason','Ava'),
    ELT(((n - 1) MOD 10) + 1, 'Mueller','Schmidt','Schneider','Fischer','Weber','Meyer','Wagner','Becker','Schulz','Hoffmann'),
    CONCAT('+49-170-', LPAD(1000000 + n * 37, 7, '0')),
    CONCAT('https://cdn.airbnb-test.local/avatars/user_', n, '.jpg'),
    CONCAT('Verified community member #', n, ' passionate about cultural travel and hospitality.'),
    DATE_ADD('2025-01-01 09:00:00', INTERVAL n DAY)
FROM seq;

-- Populate recursive referral foreign keys
UPDATE USER SET referred_by_user_id = user_id - 1 WHERE user_id > 1;

-- 2. CURRENCY (20 rows)
INSERT INTO CURRENCY (currency_code, currency_name, symbol) VALUES
('EUR','Euro','€'),('USD','US Dollar','$'),('GBP','British Pound','£'),('CHF','Swiss Franc','CHF'),
('CAD','Canadian Dollar','C$'),('AUD','Australian Dollar','A$'),('JPY','Japanese Yen','¥'),('SEK','Swedish Krona','kr'),
('NOK','Norwegian Krone','kr'),('DKK','Danish Krone','kr'),('PLN','Polish Zloty','zł'),('CZK','Czech Koruna','Kč'),
('HUF','Hungarian Forint','Ft'),('NGN','Nigerian Naira','₦'),('ZAR','South African Rand','R'),('BRL','Brazilian Real','R$'),
('MXN','Mexican Peso','Mex$'),('SGD','Singapore Dollar','S$'),('AED','UAE Dirham','د.إ'),('INR','Indian Rupee','₹');

-- 3. GUEST (20 rows: user_id 1..20)
INSERT INTO GUEST (guest_id, preferred_currency_id, emergency_contact_name, emergency_contact_phone, loyalty_tier)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    n,
    CONCAT('Emergency Contact ', n),
    CONCAT('+49-151-', LPAD(2000000 + n * 41, 7, '0')),
    ELT(((n - 1) MOD 3) + 1, 'Standard', 'Silver', 'Gold')
FROM seq;

-- 4. HOST (20 rows: user_id 21..40)
INSERT INTO HOST (host_id, payout_iban, tax_id, superhost_status, response_rate)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    20 + n,
    CONCAT('DE893704004405320130', LPAD(n, 2, '0')),
    CONCAT('DE-TAX-', 900000 + n),
    IF(n MOD 2 = 0, TRUE, FALSE),
    92.00 + (n MOD 9)
FROM seq;

-- 5. ADMIN_USER (20 rows: user_id 41..60)
INSERT INTO ADMIN_USER (admin_id, role_level, department)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    40 + n,
    ELT(((n - 1) MOD 3) + 1, 'Moderator', 'Senior Admin', 'Trust Lead'),
    ELT(((n - 1) MOD 4) + 1, 'Trust & Safety', 'Billing & Escrow', 'Dispute Resolution', 'Host Operations')
FROM seq;

-- 6. USER_VERIFICATION (20 rows)
INSERT INTO USER_VERIFICATION (user_id, doc_type, doc_number, verified_status, verified_at)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    ELT(((n - 1) MOD 3) + 1, 'Passport', 'National ID', 'Driver License'),
    CONCAT('ID-DOC-', LPAD(50000 + n * 19, 8, '0')),
    'Verified',
    DATE_ADD('2025-01-05 12:00:00', INTERVAL n DAY)
FROM seq;

-- 7. SOCIAL_CONNECTION (20 rows)
INSERT INTO SOCIAL_CONNECTION (user_id, provider_name, external_profile_id, mutual_friend_count, linked_at)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    ELT(((n - 1) MOD 3) + 1, 'Facebook', 'LinkedIn', 'Google'),
    CONCAT('oauth_ext_', 88000 + n),
    5 + (n * 3),
    DATE_ADD('2025-01-06 14:30:00', INTERVAL n DAY)
FROM seq;

-- 8. ADDRESS (20 rows)
INSERT INTO ADDRESS (street, city, state_province, postal_code, country_code, latitude, longitude)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    CONCAT(10 + n, ' Hauptstrasse'),
    ELT(((n - 1) MOD 5) + 1, 'Berlin', 'Munich', 'Hamburg', 'Frankfurt', 'Cologne'),
    ELT(((n - 1) MOD 5) + 1, 'Berlin', 'Bavaria', 'Hamburg', 'Hesse', 'North Rhine-Westphalia'),
    CONCAT('10', LPAD(100 + n, 3, '0')),
    'DE',
    52.520000 + (n * 0.01),
    13.405000 + (n * 0.01)
FROM seq;

-- 9. PROPERTY_CATEGORY (20 rows)
INSERT INTO PROPERTY_CATEGORY (category_name, description) VALUES
('Entire Apartment','Full private apartment with kitchen and bath'),
('Private Room','Private bedroom with shared common areas'),
('Shared Room','Shared sleeping space in a hostel or flat'),
('Entire Villa','Standalone luxury house with private grounds'),
('Loft Studio','Open-plan industrial or modern studio loft'),
('Penthouse Suite','Top-floor apartment with panoramic views'),
('Countryside Cottage','Cozy rural house surrounded by nature'),
('Townhouse','Multi-story urban residence'),
('Chalet','Wooden alpine cabin near ski resorts'),
('Bungalow','Single-story detached house'),
('Tiny House','Compact eco-friendly micro-home'),
('Houseboat','Floating residential boat moored at harbor'),
('Farm Stay','Working agricultural guesthouse'),
('Boutique Hotel Room','Serviced room in a small independent hotel'),
('Serviced Apartment','Furnished apartment with hotel-style amenities'),
('Guesthouse','Detached private suite on host property'),
('B&B Room','Bed and breakfast room with morning meal'),
('Duplex','Two-level apartment connected by interior stairs'),
('Historic Castle Suite','Restored suite inside a heritage castle'),
('Eco Lodge','Sustainable nature retreat accommodation');

-- 10. PROPERTY (20 rows)
INSERT INTO PROPERTY (host_id, address_id, category_id, title, description, max_guests, bedrooms, bathrooms, base_nightly_price, cleaning_fee, is_active)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    20 + n,
    n,
    n,
    CONCAT('Modern City Retreat #', n),
    CONCAT('Bright, fully furnished accommodation #', n, ' located close to public transit and dining.'),
    2 + (n MOD 5),
    1 + (n MOD 3),
    1.0 + ((n MOD 2) * 0.5),
    75.00 + (n * 10.00),
    25.00 + (n * 2.50),
    TRUE
FROM seq;

-- 11. PROPERTY_PHOTO (20 rows)
INSERT INTO PROPERTY_PHOTO (property_id, image_url, caption, display_order)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    CONCAT('https://cdn.airbnb-test.local/properties/', n, '/cover.jpg'),
    CONCAT('Main living area of Property #', n),
    1
FROM seq;

-- 12. AMENITY (20 rows)
INSERT INTO AMENITY (amenity_name, amenity_group, icon_code) VALUES
('High-Speed Wi-Fi','Essentials','wifi'),('Full Kitchen','Kitchen','kitchen'),
('Air Conditioning','Climate','ac'),('Central Heating','Climate','heating'),
('Washer','Laundry','washer'),('Dryer','Laundry','dryer'),
('Free Parking','Parking','parking'),('Dedicated Workspace','Work','desk'),
('Smart TV','Entertainment','tv'),('Coffee Maker','Kitchen','coffee'),
('Dishwasher','Kitchen','dishwasher'),('Hair Dryer','Bathroom','hairdryer'),
('Iron','Essentials','iron'),('Smoke Alarm','Safety','smoke'),
('Carbon Monoxide Alarm','Safety','co_alarm'),('First Aid Kit','Safety','first_aid'),
('Private Balcony','Outdoor','balcony'),('Swimming Pool','Outdoor','pool'),
('Gym Access','Wellness','gym'),('EV Charger','Parking','ev_charge');

-- 13. PROPERTY_AMENITY (20 rows)
INSERT INTO PROPERTY_AMENITY (property_id, amenity_id, notes)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    n,
    CONCAT('Verified operational feature for Property #', n)
FROM seq;

-- 14. AVAILABILITY_CALENDAR (20 rows)
INSERT INTO AVAILABILITY_CALENDAR (property_id, calendar_date, is_available, custom_nightly_price, min_nights)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    DATE_ADD('2026-06-01', INTERVAL n DAY),
    TRUE,
    85.00 + (n * 10.00),
    2
FROM seq;

-- 15. CANCELLATION_POLICY (20 rows)
INSERT INTO CANCELLATION_POLICY (policy_name, refund_percentage, cutoff_hours, description)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    CONCAT('Policy Tier ', n),
    IF(n <= 7, 100.00, IF(n <= 14, 50.00, 0.00)),
    24 * n,
    CONCAT('Cancellation tier #', n, ' requiring ', 24 * n, ' hours advance notice.')
FROM seq;

-- 16. BOOKING (20 rows: Ternary link GUEST + PROPERTY + CANCELLATION_POLICY)
INSERT INTO BOOKING (guest_id, property_id, policy_id, check_in_date, check_out_date, num_guests, subtotal_amount, guest_service_fee, total_paid, booking_status, created_at)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    n,
    n,
    DATE_ADD('2026-03-01', INTERVAL (n * 3) DAY),
    DATE_ADD('2026-03-01', INTERVAL (n * 3) + (2 + (n MOD 4)) DAY),
    1 + (n MOD 3),
    ((75.00 + (n * 10.00)) * (2 + (n MOD 4))) + (25.00 + (n * 2.50)),
    ROUND((((75.00 + (n * 10.00)) * (2 + (n MOD 4))) + (25.00 + (n * 2.50))) * 0.10, 2),
    (((75.00 + (n * 10.00)) * (2 + (n MOD 4))) + (25.00 + (n * 2.50))) + ROUND((((75.00 + (n * 10.00)) * (2 + (n MOD 4))) + (25.00 + (n * 2.50))) * 0.10, 2),
    'Completed',
    DATE_SUB(DATE_ADD('2026-03-01', INTERVAL (n * 3) DAY), INTERVAL 10 DAY)
FROM seq;

-- 17. PAYMENT_METHOD (20 rows)
INSERT INTO PAYMENT_METHOD (guest_id, card_brand, last_four_digits, expiry_month, expiry_year)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    ELT(((n - 1) MOD 3) + 1, 'Visa', 'Mastercard', 'Amex'),
    LPAD(1000 + n * 73, 4, '0'),
    ((n - 1) MOD 12) + 1,
    2028 + (n MOD 3)
FROM seq;

-- 18. PAYMENT (20 rows)
INSERT INTO PAYMENT (booking_id, payment_method_id, amount, transaction_ref, payment_status, paid_at)
SELECT
    booking_id,
    booking_id,
    total_paid,
    CONCAT('TXN-AIRBNB-2026-', LPAD(booking_id, 5, '0')),
    'Captured',
    created_at
FROM BOOKING;

-- 19. HOST_PAYOUT (20 rows: released 24 hours after check-in, 3% host fee)
INSERT INTO HOST_PAYOUT (booking_id, host_id, gross_amount, host_commission_fee, net_payout_amount, scheduled_release_at, payout_status)
SELECT
    booking_id,
    20 + booking_id,
    subtotal_amount,
    ROUND(subtotal_amount * 0.03, 2),
    subtotal_amount - ROUND(subtotal_amount * 0.03, 2),
    DATE_ADD(CAST(check_in_date AS DATETIME), INTERVAL 24 HOUR),
    'Released'
FROM BOOKING;

-- 20. MESSAGE (20 rows)
INSERT INTO MESSAGE (sender_id, receiver_id, property_id, booking_id, message_body, sent_at, is_read)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    20 + n,
    n,
    n,
    CONCAT('Hello Host! Confirming our arrival time for Booking #', n, '.'),
    DATE_ADD('2026-02-20 10:00:00', INTERVAL n HOUR),
    TRUE
FROM seq;

-- 21. REVIEW (20 rows: Ternary link BOOKING + Author USER + Target USER)
INSERT INTO REVIEW (booking_id, author_id, target_user_id, property_id, rating_score, comment, created_at)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    n,
    20 + n,
    n,
    4 + (n MOD 2),
    CONCAT('Fantastic stay for Booking #', n, '! Clean apartment and responsive host.'),
    DATE_ADD('2026-03-10 15:00:00', INTERVAL (n * 3) DAY)
FROM seq;

-- 22. DISPUTE_TICKET (20 rows: Ternary link BOOKING + USER + ADMIN_USER)
INSERT INTO DISPUTE_TICKET (booking_id, raised_by_user_id, assigned_admin_id, reason, resolution_notes, status, created_at)
WITH RECURSIVE seq(n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 20
)
SELECT
    n,
    n,
    40 + n,
    CONCAT('Minor amenity inquiry on Booking #', n),
    CONCAT('Reviewed by Admin #', 40 + n, '; resolved amicably with partial voucher.'),
    'Resolved',
    DATE_ADD('2026-03-11 11:00:00', INTERVAL (n * 3) DAY)
FROM seq;

-- Verification summary: confirm every table has >= 20 rows
SELECT table_name, table_rows
FROM information_schema.tables
WHERE table_schema = 'airbnb_datamart'
ORDER BY table_name;