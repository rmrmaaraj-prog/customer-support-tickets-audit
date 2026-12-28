-- Data quality checks on tickets_clean

-- DQ1. Descriptions that still contain an unfilled template placeholder, e.g. {product_purchased}
SELECT COUNT(*)              AS total_tickets,
       SUM(has_placeholder)  AS with_placeholder
FROM tickets_clean;

-- DQ2. Closed tickets whose resolution time is earlier than the first response
SELECT COUNT(*)                                   AS closed_tickets,
       SUM(resolved_before_response)              AS inconsistent,
       ROUND(100.0 * SUM(resolved_before_response) / COUNT(*), 1) AS pct_inconsistent
FROM tickets_clean
WHERE status = 'Closed';

-- DQ3. Time window covered by the timestamps
SELECT MIN(first_response_at) AS earliest_response,
       MAX(first_response_at) AS latest_response,
       MIN(resolved_at)       AS earliest_resolution,
       MAX(resolved_at)       AS latest_resolution
FROM tickets_clean;

-- DQ4. Missing values in the time and rating columns
SELECT SUM(CASE WHEN first_response_at IS NULL THEN 1 ELSE 0 END) AS missing_first_response,
       SUM(CASE WHEN resolved_at       IS NULL THEN 1 ELSE 0 END) AS missing_resolution_time,
       SUM(CASE WHEN csat              IS NULL THEN 1 ELSE 0 END) AS missing_csat
FROM tickets_clean;
