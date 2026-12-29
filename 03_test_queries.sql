-- ============================================================================
-- PROJECT: Airbnb Accommodation Booking Data Mart (DLBDSPBDM01)
-- PHASE 2: Per-Entity Verification & Test Queries (22 Queries)
-- ============================================================================

USE airbnb_datamart;

-- Slide 3 / Entity 1: USER (Tests recursive referral relationship)
SELECT u.user_id, u.first_name, u.last_name, u.email,
       CONCAT(r.first_name, ' ', r.last_name) AS referred_by
FROM USER u
LEFT JOIN USER r ON u.referred_by_user_id = r.user_id
LIMIT 10;

-- Slide 4 / Entity 2: CURRENCY
SELECT currency_id, currency_code, currency_name, symbol
FROM CURRENCY
LIMIT 10;

-- Slide 5 / Entity 3: GUEST
SELECT g.guest_id, u.first_name, u.last_name, c.currency_code, g.loyalty_tier
FROM GUEST g
JOIN USER u ON g.guest_id = u.user_id
JOIN CURRENCY c ON g.preferred_currency_id = c.currency_id
LIMIT 10;

-- Slide 6 / Entity 4: HOST
SELECT h.host_id, u.first_name, u.last_name, h.superhost_status, h.response_rate, h.payout_iban
FROM HOST h
JOIN USER u ON h.host_id = u.user_id
LIMIT 10;

-- Slide 7 / Entity 5: ADMIN_USER
SELECT a.admin_id, u.first_name, u.last_name, a.role_level, a.department
FROM ADMIN_USER a
JOIN USER u ON a.admin_id = u.user_id
LIMIT 10;

-- Slide 8 / Entity 6: USER_VERIFICATION
SELECT v.verification_id, u.email, v.doc_type, v.doc_number, v.verified_status, v.verified_at
FROM USER_VERIFICATION v
JOIN USER u ON v.user_id = u.user_id
LIMIT 10;

-- Slide 9 / Entity 7: SOCIAL_CONNECTION
SELECT s.social_id, u.first_name, u.last_name, s.provider_name, s.mutual_friend_count
FROM SOCIAL_CONNECTION s
JOIN USER u ON s.user_id = u.user_id
LIMIT 10;

-- Slide 10 / Entity 8: ADDRESS
SELECT address_id, street, city, state_province, postal_code, country_code
FROM ADDRESS
LIMIT 10;

-- Slide 11 / Entity 9: PROPERTY_CATEGORY
SELECT category_id, category_name, description
FROM PROPERTY_CATEGORY
LIMIT 10;

-- Slide 12 / Entity 10: PROPERTY
SELECT p.property_id, p.title, pc.category_name, a.city, p.base_nightly_price, p.cleaning_fee
FROM PROPERTY p
JOIN PROPERTY_CATEGORY pc ON p.category_id = pc.category_id
JOIN ADDRESS a ON p.address_id = a.address_id
LIMIT 10;

-- Slide 13 / Entity 11: PROPERTY_PHOTO
SELECT pp.photo_id, p.title, pp.image_url, pp.caption, pp.display_order
FROM PROPERTY_PHOTO pp
JOIN PROPERTY p ON pp.property_id = p.property_id
LIMIT 10;

-- Slide 14 / Entity 12: AMENITY
SELECT amenity_id, amenity_name, amenity_group, icon_code
FROM AMENITY
LIMIT 10;

-- Slide 15 / Entity 13: PROPERTY_AMENITY (M:N associative join)
SELECT p.title AS property_title, am.amenity_name, pa.notes
FROM PROPERTY_AMENITY pa
JOIN PROPERTY p ON pa.property_id = p.property_id
JOIN AMENITY am ON pa.amenity_id = am.amenity_id
LIMIT 10;

-- Slide 16 / Entity 14: AVAILABILITY_CALENDAR
SELECT ac.calendar_id, p.title, ac.calendar_date, ac.is_available, ac.custom_nightly_price, ac.min_nights
FROM AVAILABILITY_CALENDAR ac
JOIN PROPERTY p ON ac.property_id = p.property_id
LIMIT 10;

-- Slide 17 / Entity 15: CANCELLATION_POLICY
SELECT policy_id, policy_name, refund_percentage, cutoff_hours, description
FROM CANCELLATION_POLICY
LIMIT 10;

-- Slide 18 / Entity 16: BOOKING (Ternary Join: GUEST + PROPERTY + CANCELLATION_POLICY)
SELECT b.booking_id, CONCAT(u.first_name, ' ', u.last_name) AS guest_name,
       p.title AS property_title, cp.policy_name, b.check_in_date, b.total_paid, b.booking_status
FROM BOOKING b
JOIN GUEST g ON b.guest_id = g.guest_id
JOIN USER u ON g.guest_id = u.user_id
JOIN PROPERTY p ON b.property_id = p.property_id
JOIN CANCELLATION_POLICY cp ON b.policy_id = cp.policy_id
LIMIT 10;

-- Slide 19 / Entity 17: PAYMENT_METHOD
SELECT pm.payment_method_id, u.email AS guest_email, pm.card_brand, pm.last_four_digits, pm.expiry_year
FROM PAYMENT_METHOD pm
JOIN GUEST g ON pm.guest_id = g.guest_id
JOIN USER u ON g.guest_id = u.user_id
LIMIT 10;

-- Slide 20 / Entity 18: PAYMENT
SELECT pay.payment_id, pay.booking_id, pm.card_brand, pay.amount, pay.transaction_ref, pay.payment_status
FROM PAYMENT pay
JOIN PAYMENT_METHOD pm ON pay.payment_method_id = pm.payment_method_id
LIMIT 10;

-- Slide 21 / Entity 19: HOST_PAYOUT (Verifies 24h escrow release & 3% commission)
SELECT hp.payout_id, hp.booking_id, CONCAT(u.first_name, ' ', u.last_name) AS host_name,
       hp.gross_amount, hp.host_commission_fee, hp.net_payout_amount, hp.scheduled_release_at, hp.payout_status
FROM HOST_PAYOUT hp
JOIN HOST h ON hp.host_id = h.host_id
JOIN USER u ON h.host_id = u.user_id
LIMIT 10;

-- Slide 22 / Entity 20: MESSAGE
SELECT m.message_id, s.email AS sender, r.email AS receiver, p.title AS property, m.message_body
FROM MESSAGE m
JOIN USER s ON m.sender_id = s.user_id
JOIN USER r ON m.receiver_id = r.user_id
JOIN PROPERTY p ON m.property_id = p.property_id
LIMIT 10;

-- Slide 23 / Entity 21: REVIEW (Ternary Join: BOOKING + Author USER + Target USER)
SELECT rev.review_id, rev.booking_id, a.first_name AS reviewer, t.first_name AS reviewee,
       p.title AS property, rev.rating_score, rev.comment
FROM REVIEW rev
JOIN USER a ON rev.author_id = a.user_id
JOIN USER t ON rev.target_user_id = t.user_id
JOIN PROPERTY p ON rev.property_id = p.property_id
LIMIT 10;

-- Slide 24 / Entity 22: DISPUTE_TICKET (Ternary Join: BOOKING + Complainant USER + ADMIN_USER)
SELECT dt.ticket_id, dt.booking_id, u.email AS raised_by,
       CONCAT(au.first_name, ' ', au.last_name) AS assigned_admin, dt.reason, dt.status
FROM DISPUTE_TICKET dt
JOIN USER u ON dt.raised_by_user_id = u.user_id
JOIN ADMIN_USER adm ON dt.assigned_admin_id = adm.admin_id
JOIN USER au ON adm.admin_id = au.user_id
LIMIT 10;