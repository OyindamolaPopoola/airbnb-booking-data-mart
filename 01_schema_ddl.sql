-- ============================================================================
-- PROJECT: Airbnb Accommodation Booking Data Mart (DLBDSPBDM01)
-- PHASE 2: Database Schema Creation Script (DDL)
-- DBMS: MySQL 8.0+ / MariaDB 10.6+
-- NORMALIZATION: Third Normal Form (3NF)
-- ============================================================================

DROP DATABASE IF EXISTS airbnb_datamart;
CREATE DATABASE airbnb_datamart CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE airbnb_datamart;

-- ============================================================================
-- DOMAIN 1: USER & VERIFICATION (7 Tables)
-- ============================================================================

-- 1. USER: Core platform accounts (includes recursive referral FK)
CREATE TABLE USER (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    referred_by_user_id INT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(30) NOT NULL,
    profile_photo_url VARCHAR(500) NOT NULL,
    bio TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_referral FOREIGN KEY (referred_by_user_id)
        REFERENCES USER(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 2. CURRENCY: ISO 4217 supported billing currencies
CREATE TABLE CURRENCY (
    currency_id INT AUTO_INCREMENT PRIMARY KEY,
    currency_code CHAR(3) NOT NULL UNIQUE,
    currency_name VARCHAR(50) NOT NULL,
    symbol VARCHAR(10) NOT NULL
) ENGINE=InnoDB;

-- 3. GUEST: Specialized subtype of USER for travelers
CREATE TABLE GUEST (
    guest_id INT PRIMARY KEY,
    preferred_currency_id INT NOT NULL,
    emergency_contact_name VARCHAR(150) NOT NULL,
    emergency_contact_phone VARCHAR(30) NOT NULL,
    loyalty_tier VARCHAR(30) NOT NULL DEFAULT 'Standard',
    CONSTRAINT fk_guest_user FOREIGN KEY (guest_id)
        REFERENCES USER(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_guest_currency FOREIGN KEY (preferred_currency_id)
        REFERENCES CURRENCY(currency_id)
) ENGINE=InnoDB;

-- 4. HOST: Specialized subtype of USER for accommodation owners
CREATE TABLE HOST (
    host_id INT PRIMARY KEY,
    payout_iban VARCHAR(50) NOT NULL,
    tax_id VARCHAR(50) NOT NULL,
    superhost_status BOOLEAN NOT NULL DEFAULT FALSE,
    response_rate DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    CONSTRAINT fk_host_user FOREIGN KEY (host_id)
        REFERENCES USER(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. ADMIN_USER: Specialized subtype of USER for platform staff
CREATE TABLE ADMIN_USER (
    admin_id INT PRIMARY KEY,
    role_level VARCHAR(50) NOT NULL,
    department VARCHAR(100) NOT NULL,
    CONSTRAINT fk_admin_user FOREIGN KEY (admin_id)
        REFERENCES USER(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. USER_VERIFICATION: Government ID verification audit log
CREATE TABLE USER_VERIFICATION (
    verification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    doc_type VARCHAR(50) NOT NULL,
    doc_number VARCHAR(100) NOT NULL,
    verified_status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    verified_at DATETIME NULL,
    CONSTRAINT fk_verification_user FOREIGN KEY (user_id)
        REFERENCES USER(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 7. SOCIAL_CONNECTION: External social network links for mutual trust display
CREATE TABLE SOCIAL_CONNECTION (
    social_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    provider_name VARCHAR(50) NOT NULL,
    external_profile_id VARCHAR(150) NOT NULL,
    mutual_friend_count INT NOT NULL DEFAULT 0,
    linked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_social_user FOREIGN KEY (user_id)
        REFERENCES USER(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- DOMAIN 2: PROPERTY & LISTING (6 Tables)
-- ============================================================================

-- 8. ADDRESS: Normalized geographic locations for listings
CREATE TABLE ADDRESS (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state_province VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country_code CHAR(2) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL
) ENGINE=InnoDB;

-- 9. PROPERTY_CATEGORY: Lookup table for accommodation types
CREATE TABLE PROPERTY_CATEGORY (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- 10. PROPERTY: Core accommodation listings managed by hosts
CREATE TABLE PROPERTY (
    property_id INT AUTO_INCREMENT PRIMARY KEY,
    host_id INT NOT NULL,
    address_id INT NOT NULL UNIQUE,
    category_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    max_guests INT NOT NULL,
    bedrooms INT NOT NULL,
    bathrooms DECIMAL(3,1) NOT NULL,
    base_nightly_price DECIMAL(10,2) NOT NULL,
    cleaning_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_property_host FOREIGN KEY (host_id)
        REFERENCES HOST(host_id) ON DELETE CASCADE,
    CONSTRAINT fk_property_address FOREIGN KEY (address_id)
        REFERENCES ADDRESS(address_id),
    CONSTRAINT fk_property_category FOREIGN KEY (category_id)
        REFERENCES PROPERTY_CATEGORY(category_id)
) ENGINE=InnoDB;

-- 11. PROPERTY_PHOTO: Image gallery for properties
CREATE TABLE PROPERTY_PHOTO (
    photo_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    caption VARCHAR(255) NULL,
    display_order INT NOT NULL DEFAULT 1,
    CONSTRAINT fk_photo_property FOREIGN KEY (property_id)
        REFERENCES PROPERTY(property_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 12. AMENITY: Master catalog of property features
CREATE TABLE AMENITY (
    amenity_id INT AUTO_INCREMENT PRIMARY KEY,
    amenity_name VARCHAR(100) NOT NULL UNIQUE,
    amenity_group VARCHAR(50) NOT NULL,
    icon_code VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 13. PROPERTY_AMENITY: Associative M:N bridge between PROPERTY and AMENITY
CREATE TABLE PROPERTY_AMENITY (
    property_id INT NOT NULL,
    amenity_id INT NOT NULL,
    notes VARCHAR(255) NULL,
    PRIMARY KEY (property_id, amenity_id),
    CONSTRAINT fk_pa_property FOREIGN KEY (property_id)
        REFERENCES PROPERTY(property_id) ON DELETE CASCADE,
    CONSTRAINT fk_pa_amenity FOREIGN KEY (amenity_id)
        REFERENCES AMENITY(amenity_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- DOMAIN 3: CALENDAR & PRICING (2 Tables)
-- ============================================================================

-- 14. AVAILABILITY_CALENDAR: Date-level availability and custom seasonal rates
CREATE TABLE AVAILABILITY_CALENDAR (
    calendar_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT NOT NULL,
    calendar_date DATE NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    custom_nightly_price DECIMAL(10,2) NULL,
    min_nights INT NOT NULL DEFAULT 1,
    CONSTRAINT fk_calendar_property FOREIGN KEY (property_id)
        REFERENCES PROPERTY(property_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 15. CANCELLATION_POLICY: Standardized refund policy tiers
CREATE TABLE CANCELLATION_POLICY (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_name VARCHAR(50) NOT NULL UNIQUE,
    refund_percentage DECIMAL(5,2) NOT NULL,
    cutoff_hours INT NOT NULL,
    description VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- ============================================================================
-- DOMAIN 4: BOOKING & FINANCIALS (4 Tables)
-- ============================================================================

-- 16. BOOKING: Ternary relationship (GUEST + PROPERTY + CANCELLATION_POLICY)
CREATE TABLE BOOKING (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    guest_id INT NOT NULL,
    property_id INT NOT NULL,
    policy_id INT NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    num_guests INT NOT NULL,
    subtotal_amount DECIMAL(10,2) NOT NULL,
    guest_service_fee DECIMAL(10,2) NOT NULL,
    total_paid DECIMAL(10,2) NOT NULL,
    booking_status VARCHAR(30) NOT NULL DEFAULT 'Confirmed',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_booking_guest FOREIGN KEY (guest_id)
        REFERENCES GUEST(guest_id),
    CONSTRAINT fk_booking_property FOREIGN KEY (property_id)
        REFERENCES PROPERTY(property_id),
    CONSTRAINT fk_booking_policy FOREIGN KEY (policy_id)
        REFERENCES CANCELLATION_POLICY(policy_id)
) ENGINE=InnoDB;

-- 17. PAYMENT_METHOD: Stored credit cards for guests
CREATE TABLE PAYMENT_METHOD (
    payment_method_id INT AUTO_INCREMENT PRIMARY KEY,
    guest_id INT NOT NULL,
    card_brand VARCHAR(30) NOT NULL,
    last_four_digits CHAR(4) NOT NULL,
    expiry_month TINYINT NOT NULL,
    expiry_year SMALLINT NOT NULL,
    CONSTRAINT fk_pm_guest FOREIGN KEY (guest_id)
        REFERENCES GUEST(guest_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 18. PAYMENT: Guest credit card payments collected by platform
CREATE TABLE PAYMENT (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    payment_method_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    transaction_ref VARCHAR(100) NOT NULL UNIQUE,
    payment_status VARCHAR(30) NOT NULL DEFAULT 'Captured',
    paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id)
        REFERENCES BOOKING(booking_id),
    CONSTRAINT fk_payment_method FOREIGN KEY (payment_method_id)
        REFERENCES PAYMENT_METHOD(payment_method_id)
) ENGINE=InnoDB;

-- 19. HOST_PAYOUT: Escrow payouts released 24 hours after guest arrival
CREATE TABLE HOST_PAYOUT (
    payout_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    host_id INT NOT NULL,
    gross_amount DECIMAL(10,2) NOT NULL,
    host_commission_fee DECIMAL(10,2) NOT NULL,
    net_payout_amount DECIMAL(10,2) NOT NULL,
    scheduled_release_at DATETIME NOT NULL,
    payout_status VARCHAR(30) NOT NULL DEFAULT 'Held',
    CONSTRAINT fk_payout_booking FOREIGN KEY (booking_id)
        REFERENCES BOOKING(booking_id),
    CONSTRAINT fk_payout_host FOREIGN KEY (host_id)
        REFERENCES HOST(host_id)
) ENGINE=InnoDB;

-- ============================================================================
-- DOMAIN 5: COMMUNICATION, REVIEWS & DISPUTES (3 Tables)
-- ============================================================================

-- 20. MESSAGE: Threaded messaging between guests and hosts
CREATE TABLE MESSAGE (
    message_id INT AUTO_INCREMENT PRIMARY KEY,
    sender_id INT NOT NULL,
    receiver_id INT NOT NULL,
    property_id INT NOT NULL,
    booking_id INT NULL,
    message_body TEXT NOT NULL,
    sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_msg_sender FOREIGN KEY (sender_id)
        REFERENCES USER(user_id),
    CONSTRAINT fk_msg_receiver FOREIGN KEY (receiver_id)
        REFERENCES USER(user_id),
    CONSTRAINT fk_msg_property FOREIGN KEY (property_id)
        REFERENCES PROPERTY(property_id),
    CONSTRAINT fk_msg_booking FOREIGN KEY (booking_id)
        REFERENCES BOOKING(booking_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 21. REVIEW: Ternary relationship (BOOKING + Author USER + Target USER)
CREATE TABLE REVIEW (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    author_id INT NOT NULL,
    target_user_id INT NOT NULL,
    property_id INT NOT NULL,
    rating_score TINYINT NOT NULL,
    comment TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_review_booking FOREIGN KEY (booking_id)
        REFERENCES BOOKING(booking_id),
    CONSTRAINT fk_review_author FOREIGN KEY (author_id)
        REFERENCES USER(user_id),
    CONSTRAINT fk_review_target FOREIGN KEY (target_user_id)
        REFERENCES USER(user_id),
    CONSTRAINT fk_review_property FOREIGN KEY (property_id)
        REFERENCES PROPERTY(property_id)
) ENGINE=InnoDB;

-- 22. DISPUTE_TICKET: Ternary relationship (BOOKING + Complainant USER + ADMIN_USER)
CREATE TABLE DISPUTE_TICKET (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    raised_by_user_id INT NOT NULL,
    assigned_admin_id INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    resolution_notes TEXT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Open',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_dispute_booking FOREIGN KEY (booking_id)
        REFERENCES BOOKING(booking_id),
    CONSTRAINT fk_dispute_user FOREIGN KEY (raised_by_user_id)
        REFERENCES USER(user_id),
    CONSTRAINT fk_dispute_admin FOREIGN KEY (assigned_admin_id)
        REFERENCES ADMIN_USER(admin_id)
) ENGINE=InnoDB;