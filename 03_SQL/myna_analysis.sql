-- =====================================================
-- MYNA DATA ANALYST INTERNSHIP ASSIGNMENT
-- TASK C: SQL ANALYSIS
-- Database: myna_analytics
-- SQL Dialect: PostgreSQL
--
-- Tables:
--   users
--   events
--   chatbot_interactions
--
-- Note:
-- Data-quality exceptions were intentionally retained and
-- flagged where appropriate. Review each query's notes for
-- the scope and limitations of its results.
-- =====================================================


-- =====================================================
-- QUERY 1: Registered Users Overall and by State
-- Purpose: Calculate total unique registered users
-- and their distribution across different states.
-- SQL Concepts: GROUPING SETS, GROUPING, COUNT DISTINCT
-- SQL Dialect: PostgreSQL
-- =====================================================

SELECT
    CASE
        WHEN GROUPING(state) = 1 THEN 'Overall'
        ELSE COALESCE(state, 'Unknown')
    END AS state,
    COUNT(DISTINCT user_id) AS registered_users
FROM users
GROUP BY GROUPING SETS (
    (),
    (state)
)
ORDER BY
    GROUPING(state) DESC,
    registered_users DESC;


-- =====================================================
-- QUERY 2: Events by Event Name and Platform
-- Purpose: Analyze event activity across platforms.
-- SQL Concepts: GROUP BY, COUNT, COUNT DISTINCT
-- SQL Dialect: PostgreSQL
--
-- Note: Includes flagged event records, including the
-- unknown event and unmatched user ID. The unique user
-- count represents distinct user IDs, not only registered
-- users.
-- =====================================================

SELECT
    event_name,
    platform,
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_id) AS unique_users
FROM events
GROUP BY
    event_name,
    platform
ORDER BY
    total_events DESC;


-- =====================================================
-- QUERY 3: Chatbot Starters and Registration Percentage
-- Purpose: Calculate unique registered users who
-- started the chatbot and their percentage of all
-- registered users.
-- SQL Concepts: CTE, COUNT DISTINCT, INNER JOIN, CROSS JOIN
-- SQL Dialect: PostgreSQL
-- =====================================================

WITH registered_users AS (
    SELECT
        COUNT(DISTINCT user_id) AS total_users
    FROM users
),
chatbot_starters AS (
    SELECT
        COUNT(DISTINCT e.user_id) AS starter_users
    FROM events e
    INNER JOIN users u
        ON e.user_id = u.user_id
    WHERE e.event_name = 'chatbot_start'
)

SELECT
    r.total_users AS total_registered_users,
    c.starter_users AS chatbot_starters,
    ROUND(
        100.0 * c.starter_users /
        NULLIF(r.total_users, 0),
        2
    ) AS chatbot_starter_percentage
FROM registered_users r
CROSS JOIN chatbot_starters c;


-- =====================================================
-- QUERY 4: Monthly Active Registered Users
-- Purpose: Calculate unique registered users active
-- during each calendar month.
-- Definition: A registered user is active if they
-- performed at least one recorded event that month.
-- SQL Concepts: INNER JOIN, DATE_TRUNC, COUNT DISTINCT
-- SQL Dialect: PostgreSQL
-- =====================================================

SELECT
    DATE_TRUNC('month', e.event_timestamp)::DATE
        AS activity_month,
    COUNT(DISTINCT e.user_id) AS monthly_active_users
FROM events e
INNER JOIN users u
    ON e.user_id = u.user_id
WHERE e.event_timestamp IS NOT NULL
GROUP BY DATE_TRUNC('month', e.event_timestamp)
ORDER BY activity_month;


-- =====================================================
-- QUERY 5: User-Level Activity Summary
-- Purpose: Combine user registration, event activity,
-- and chatbot interactions into one user-level report.
-- SQL Concepts: CTE, GROUP BY, MAX, LEFT JOIN, COALESCE
-- SQL Dialect: PostgreSQL
--
-- Note: Event and chatbot summaries are aggregated
-- separately before joining to prevent row multiplication.
-- Users without activity are retained in the result.
-- =====================================================

WITH event_summary AS (
    SELECT
        user_id,
        COUNT(*) AS total_events,
        MAX(event_timestamp) AS latest_event
    FROM events
    GROUP BY user_id
),
chatbot_summary AS (
    SELECT
        user_id,
        COUNT(*) AS total_chatbot_interactions,
        MAX(interaction_timestamp) AS latest_chatbot_activity
    FROM chatbot_interactions
    GROUP BY user_id
)

SELECT
    u.user_id,
    u.signup_date,
    u.state,
    COALESCE(e.total_events, 0) AS total_events,
    COALESCE(c.total_chatbot_interactions, 0)
        AS total_chatbot_interactions,
    GREATEST(
        e.latest_event,
        c.latest_chatbot_activity
    ) AS most_recent_activity
FROM users u
LEFT JOIN event_summary e
    ON u.user_id = e.user_id
LEFT JOIN chatbot_summary c
    ON u.user_id = c.user_id
ORDER BY u.user_id;


-- =====================================================
-- QUERY 6: Rank States by Registered Users
-- Purpose: Rank states based on their registered
-- user count, from highest to lowest.
-- SQL Concepts: CTE, GROUP BY, DENSE_RANK window function
-- SQL Dialect: PostgreSQL
-- =====================================================

WITH state_summary AS (
    SELECT
        COALESCE(state, 'Unknown') AS state,
        COUNT(DISTINCT user_id) AS registered_users
    FROM users
    GROUP BY COALESCE(state, 'Unknown')
)

SELECT
    state,
    registered_users,
    DENSE_RANK() OVER (
        ORDER BY registered_users DESC
    ) AS state_rank
FROM state_summary
ORDER BY state_rank;


-- =====================================================
-- QUERY 7: Signup-Month Retention Analysis
-- Purpose: Identify users active during their signup
-- month but not active in the following calendar month.
-- Retention definition: At least one recorded event
-- in the calendar month immediately after signup.
-- SQL Concepts: CTE, INNER JOIN, LEFT JOIN, DATE_TRUNC
-- SQL Dialect: PostgreSQL
--
-- Limitation: The denominator includes only registered
-- users with at least one event during their signup month.
-- It does not represent all registered users or overall
-- churn. Signup cohorts in this dataset cover August to
-- October 2026.
-- =====================================================

WITH signup_month_activity AS (
    SELECT DISTINCT
        u.user_id,
        DATE_TRUNC('month', u.signup_date)::DATE
            AS signup_month
    FROM users u
    INNER JOIN events e
        ON u.user_id = e.user_id
       AND DATE_TRUNC('month', e.event_timestamp)
           = DATE_TRUNC('month', u.signup_date)
    WHERE e.event_timestamp IS NOT NULL
),
next_month_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', event_timestamp)::DATE
            AS activity_month
    FROM events
    WHERE event_timestamp IS NOT NULL
)

SELECT
    COUNT(*) AS signup_month_active_users,
    COUNT(n.user_id) AS retained_next_month,
    COUNT(*) - COUNT(n.user_id)
        AS not_retained_next_month,
    ROUND(
        100.0 * (COUNT(*) - COUNT(n.user_id))
        / NULLIF(COUNT(*), 0),
        2
    ) AS not_retained_percentage
FROM signup_month_activity s
LEFT JOIN next_month_activity n
    ON s.user_id = n.user_id
   AND n.activity_month =
       (s.signup_month + INTERVAL '1 month')::DATE;


-- =====================================================
-- END OF TASK C: These are SEVEN SQL ANALYSIS QUERIES
-- =====================================================
