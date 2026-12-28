-- STEP 1: build a clean analysis table from the raw import.
-- Personal columns (name, email) and free text are left out on purpose.
DROP TABLE IF EXISTS tickets_clean;

CREATE TABLE tickets_clean AS
SELECT
    "Ticket ID"                       AS ticket_id,
    "Customer Age"                    AS customer_age,
    CASE WHEN "Customer Age" < 25 THEN '18-24'
         WHEN "Customer Age" < 35 THEN '25-34'
         WHEN "Customer Age" < 45 THEN '35-44'
         WHEN "Customer Age" < 55 THEN '45-54'
         ELSE '55+' END               AS age_band,
    "Customer Gender"                 AS gender,
    "Product Purchased"               AS product,
    date("Date of Purchase")          AS purchase_date,
    "Ticket Type"                     AS ticket_type,
    "Ticket Subject"                  AS ticket_subject,
    "Ticket Status"                   AS status,
    "Ticket Priority"                 AS priority,
    "Ticket Channel"                  AS channel,
    "First Response Time"             AS first_response_at,
    "Time to Resolution"              AS resolved_at,
    "Customer Satisfaction Rating"    AS csat,
    -- data-quality flags
    CASE WHEN "Ticket Description" LIKE '%{%}%' THEN 1 ELSE 0 END AS has_placeholder,
    CASE WHEN "Time to Resolution" IS NOT NULL
          AND "First Response Time" IS NOT NULL
          AND "Time to Resolution" < "First Response Time"
         THEN 1 ELSE 0 END            AS resolved_before_response,
    -- resolution hours only where the timestamps make sense
    CASE WHEN "Time to Resolution" IS NOT NULL
          AND "First Response Time" IS NOT NULL
          AND "Time to Resolution" >= "First Response Time"
         THEN ROUND((julianday("Time to Resolution") - julianday("First Response Time")) * 24, 1)
    END                               AS resolution_hours
FROM raw_tickets;
