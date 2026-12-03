-- MYNA ASSIGNMENT - SCHEMA, KEYS AND LOAD (PostgreSQL). Run BEFORE myna_analysis.sql
-- CREATE DATABASE myna_analytics;  -- run once, then connect to it
DROP TABLE IF EXISTS chatbot_interactions, events, users CASCADE;

CREATE TABLE users (                       -- one row per registered user
    user_id VARCHAR(10) PRIMARY KEY, signup_date DATE NOT NULL, state VARCHAR(50),
    age_group VARCHAR(10), acquisition_channel VARCHAR(50), platform VARCHAR(20), data_quality_flag TEXT);

CREATE TABLE events (                      -- one row per platform event
    event_id VARCHAR(10) PRIMARY KEY, user_id VARCHAR(10), event_name VARCHAR(50) NOT NULL,
    event_timestamp TIMESTAMP,             -- 1 NULL retained and flagged
    platform VARCHAR(20), session_id VARCHAR(10), data_quality_flag TEXT);

CREATE TABLE chatbot_interactions (        -- one row per chatbot conversation
    interaction_id VARCHAR(10) PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL REFERENCES users(user_id),
    interaction_timestamp TIMESTAMP NOT NULL, topic VARCHAR(50), response_status VARCHAR(20),
    message_count INT,                     -- original (1 negative value kept for audit)
    data_quality_flag TEXT,
    message_count_clean INT CHECK (message_count_clean IS NULL OR message_count_clean >= 0));

-- Load cleaned CSVs (adjust path, or use pgAdmin Import/Export)
-- \copy users FROM '02_Cleaned_Data/users.csv' CSV HEADER
-- \copy events FROM '02_Cleaned_Data/events.csv' CSV HEADER
-- \copy chatbot_interactions FROM '02_Cleaned_Data/chatbot_interactions.csv' CSV HEADER

-- NOT VALID: enforced for NEW rows, tolerates the one audited orphan (U9999)
ALTER TABLE events ADD CONSTRAINT fk_events_user FOREIGN KEY (user_id) REFERENCES users(user_id) NOT VALID;

-- Production duplicate guard (business key on top of the PK)
CREATE UNIQUE INDEX ux_events_business_key ON events (user_id, event_name, event_timestamp, session_id);
-- Idempotent load: INSERT INTO events (...) SELECT ... FROM staging_events ON CONFLICT (event_id) DO NOTHING;

-- Pre-join checks
SELECT user_id, COUNT(*) FROM users GROUP BY user_id HAVING COUNT(*) > 1;            -- expect 0 rows
SELECT e.user_id, COUNT(*) FROM events e LEFT JOIN users u USING (user_id)
WHERE u.user_id IS NULL GROUP BY e.user_id;                                          -- expect U9999 only
