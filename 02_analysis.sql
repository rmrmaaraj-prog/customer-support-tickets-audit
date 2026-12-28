-- Q1. How are tickets split by status?
SELECT status, COUNT(*) AS tickets,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM tickets_clean), 1) AS pct
FROM tickets_clean
GROUP BY status
ORDER BY tickets DESC;

-- Q2. Share of tickets still unresolved (not Closed), by ticket type
SELECT ticket_type,
       COUNT(*) AS tickets,
       SUM(CASE WHEN status <> 'Closed' THEN 1 ELSE 0 END) AS not_closed,
       ROUND(100.0 * SUM(CASE WHEN status <> 'Closed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_not_closed
FROM tickets_clean
GROUP BY ticket_type
ORDER BY pct_not_closed DESC;

-- Q3. Same view by channel
SELECT channel,
       COUNT(*) AS tickets,
       ROUND(100.0 * SUM(CASE WHEN status <> 'Closed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_not_closed
FROM tickets_clean
GROUP BY channel
ORDER BY pct_not_closed DESC;

-- Q4. Top 10 products by number of tickets
SELECT product, COUNT(*) AS tickets
FROM tickets_clean
GROUP BY product
ORDER BY tickets DESC
LIMIT 10;

-- Q5. Customer satisfaction (closed tickets only) by ticket type
SELECT ticket_type,
       COUNT(csat) AS rated_tickets,
       ROUND(AVG(csat), 2) AS avg_csat
FROM tickets_clean
WHERE csat IS NOT NULL
GROUP BY ticket_type
ORDER BY avg_csat DESC;

-- Q6. Customer satisfaction by channel
SELECT channel,
       COUNT(csat) AS rated_tickets,
       ROUND(AVG(csat), 2) AS avg_csat
FROM tickets_clean
WHERE csat IS NOT NULL
GROUP BY channel
ORDER BY avg_csat DESC;

-- Q7. Data-quality summary: what is wrong with this dataset?
SELECT
    COUNT(*)                                                   AS total_tickets,
    SUM(has_placeholder)                                       AS descriptions_with_unfilled_placeholder,
    SUM(CASE WHEN status = 'Closed' THEN 1 ELSE 0 END)         AS closed_tickets,
    SUM(resolved_before_response)                              AS resolved_before_first_response,
    ROUND(100.0 * SUM(resolved_before_response)
          / SUM(CASE WHEN status = 'Closed' THEN 1 ELSE 0 END), 1) AS pct_of_closed_inconsistent,
    MIN(first_response_at)                                     AS earliest_response,
    MAX(first_response_at)                                     AS latest_response
FROM tickets_clean;
