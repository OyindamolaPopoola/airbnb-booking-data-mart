# Airbnb-Style Accommodation Booking Data Mart (3NF MySQL)

An end-to-end relational data mart (`airbnb_datamart`) designed, normalized to Third Normal Form (3NF), implemented, and verified in **MySQL (InnoDB)** for my University course *Build a Data Mart in SQL *.

## Project Overview

Peer-to-peer short-term accommodation platforms manage complex, multi-party interactions between guests, hosts, payment processors, and platform administrators. Without a strictly normalized relational database, operations risk double-booked dates, inconsistent pricing, unverified escrow payouts, and fragmented dispute tracking.

This project models and implements an operational data mart that enforces transactional integrity, prevents scheduling conflicts, and automates core marketplace financial rules:
* **10% guest service fee** calculation on bookings
* **3% host commission** deduction
* **24-hour post-check-in escrow hold** before releasing net payouts (`HOST_PAYOUT`)

## Entity-Relationship Diagram

![Airbnb Data Mart ERM](images/air<img width="2991" height="1712" alt="Airbnb_Data_Mart_ERM" src="https://github.com/user-attachments/assets/23c1d536-d779-48fb-b1bc-7814f76ab761" />
bnb_erm_diagram.png)

## Architecture & Schema Highlights

The database consists of **22 normalized entities (3NF)** modeled in **Crow's Foot notation** across five logical domains:
1. **User & Identity Verification**
2. **Property & Listing Management**
3. **Availability & Dynamic Pricing**
4. **Booking & Financial Escrow**
5. **Messaging, Reviews & Dispute Resolution**

**Key relational modeling patterns included:**
* **Subtype Specialization:** Central `USER` supertype linked 1:1 to `GUEST`, `HOST`, and `ADMIN_USER`.
* **Recursive Relationship:** Self-referencing foreign key (`referred_by_user_id`) on `USER` for peer-to-peer referrals.
* **Associative (M:N) Bridge Table:** `PROPERTY_AMENITY` linking listings to standardized amenities.
* **Three Ternary Relationships:**
  * `BOOKING` (`GUEST`, `PROPERTY`, `CANCELLATION_POLICY`)
  * `REVIEW` (`BOOKING`, review author `USER`, review target `USER`)
  * `DISPUTE_TICKET` (`BOOKING`, complainant `USER`, `ADMIN_USER`)

## Technical Implementation

* **Schema Creation (DDL):** Built in strict topological dependency order using the `InnoDB` engine and `utf8mb4` encoding, enforcing `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE CASCADE` / `ON DELETE SET NULL`), `UNIQUE` (preventing duplicate `(property_id, calendar_date)` entries), and `CHECK` constraints.
* **Synthetic Data Generation (DML):** Seeded all 22 tables with **20+ realistic rows each (480+ records total)** using recursive Common Table Expressions (`WITH RECURSIVE`) and chronologically synchronized date arithmetic across availability, bookings, payments, and payouts.
* **Query Verification:** Executed **22 multi-table SQL verification queries** covering recursive, associative, and ternary joins to confirm data integrity and business logic accuracy.

## Repository Structure

```text
airbnb-booking-data-mart/
├── sql/                                 # Executable SQL scripts
│   ├── 01_schema_ddl.sql                # Database & 22-table 3NF schema creation
│   ├── 02_insert_dummy_data.sql         # Recursive CTE data seeding (480+ rows)
│   ├── 03_test_queries.sql              # 22 verification & join queries
│   └── airbnb_datamart_master.sql       # Idempotent all-in-one master script
├── docs/                                # Supporting documentation
│   ├── erd_and_requirements.pdf         # Requirements, ERM & Data Dictionary
│   ├── implementation_slides.pdf        # 24-slide implementation & verification walkthrough
│   └── project_summary_abstract.pdf     # 2-page executive summary & architecture overview
├── images/
│   └── airbnb_erm_diagram.png           # Crow's Foot ERM diagram
└── README.md
