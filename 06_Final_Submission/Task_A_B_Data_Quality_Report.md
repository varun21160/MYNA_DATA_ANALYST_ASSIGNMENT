# Myna Data Analyst Internship Assignment
## Task A & B — Data Understanding and Data Cleaning Report

### 1. Task A: Data Understanding

Three datasets were provided:

| Dataset | Cleaned records | Primary key |
|---|---:|---|
| Users | 120 | user_id |
| Events | 1,380 | event_id |
| Chatbot Interactions | 450 | interaction_id |

**Table relationships:**
- `users.user_id` → `events.user_id` (one-to-many)
- `users.user_id` → `chatbot_interactions.user_id` (one-to-many)

**Duplicate prevention and validation:**
- Exact duplicate rows were removed, retaining one original record.
- Primary keys were configured to enforce record uniqueness.
- Primary-key uniqueness and NULL checks returned zero issues.
- Foreign-key relationships were checked using unmatched-user audits.
- The events foreign key was restored using PostgreSQL's `NOT VALID` option to preserve the existing unmatched record while enforcing the relationship for new records.
- Aggregations were performed before joining event and chatbot summaries to avoid row multiplication.

### 2. Task B: Data Cleaning

| Dataset | Issue identified | Cleaning action | Records |
|---|---|---|---:|
| Users | Exact duplicate | Removed duplicate | 1 |
| Events | Exact duplicate | Removed duplicate | 1 |
| Chatbot | Exact duplicate | Removed duplicate | 1 |
| Users | Missing state | Replaced with `Unknown` | 1 |
| Users | Missing acquisition channel | Replaced with `Unknown` | 1 |
| Events | Missing timestamp | Retained and flagged | 1 |
| Events | Unmatched user ID (`U9999`) | Retained for audit | 1 |
| Events | Unknown event name | Retained and flagged | 1 |
| Chatbot | Missing topic | Replaced with `Unspecified` | 1 |
| Chatbot | Negative message count | Original retained; cleaned value set to NULL | 1 |

### 3. Data Quality Rules

1. **Uniqueness:** User IDs, event IDs and interaction IDs must be unique and non-NULL.
2. **Referential integrity:** Event and chatbot user IDs should match an existing registered user. Unmatched records must be flagged and investigated rather than silently deleted.
3. **Validity:** Message counts must be non-negative integers. Required timestamps and categorical values must be checked, and unknown event names must be flagged for clarification.

### 4. Final Database Validation

| Validation | Result |
|---|---:|
| Users imported | 120 |
| Events imported | 1,380 |
| Chatbot interactions imported | 450 |
| Duplicate primary keys | 0 |
| NULL primary keys | 0 |
| Unmatched event user IDs | 1 |
| Unmatched chatbot user IDs | 0 |
| Missing event timestamps | 1 |
| Unknown event names | 1 |
| Negative original message counts | 1 |
| Invalid cleaned message counts | 1 |

The events staging table and main table were reconciled: 1,380 records in each, with zero missing or extra event IDs.

### 5. Tools Used

- Microsoft Excel — data inspection and cleaning
- Python / Pandas — data preparation
- PostgreSQL — table creation, importing, validation and analysis
- pgAdmin — SQL execution and database verification

**SQL dialect:** PostgreSQL

**Note:** Existing data-quality exceptions were intentionally retained and documented where deletion would have caused information loss.