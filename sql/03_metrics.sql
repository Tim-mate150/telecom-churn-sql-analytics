-- 1. Общий KPI по базе и выручке --
SELECT
    COUNT(*)                                                   AS total_clients,
    COUNT(*) FILTER (WHERE churn)                              AS churned_clients,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn) / COUNT(*), 2) AS churn_rate_pct,
    SUM(monthly_charges)                                       AS total_mrr,
    SUM(monthly_charges) FILTER (WHERE churn)                  AS lost_mrr,
    ROUND(100.0 * SUM(monthly_charges) FILTER (WHERE churn)
          / SUM(monthly_charges), 2)                           AS lost_mrr_pct
FROM billing;

-- 2. Отток, медиана и 90-й перцентиль чека по типу контракта --
SELECT
    contract,
    COUNT(*) AS total_clients,
    ROUND(100.0 * COUNT(*) FILTER (WHERE churn) / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2) AS avg_check,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY monthly_charges)::NUMERIC, 2) AS median_charge,
    ROUND(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY monthly_charges)::NUMERIC, 2) AS pert_90
FROM billing
GROUP BY contract
ORDER BY churn_rate_pct DESC;

-- 3. Отток по сроку жизни клиента (tenure) --
WITH tenure_stats AS (
    SELECT
        CASE
            WHEN c.tenure <= 6  THEN '0-6 мес'
            WHEN c.tenure <= 12 THEN '7-12 мес'
            WHEN c.tenure <= 24 THEN '13-24 мес'
            ELSE '25+ мес'
        END                             AS tenure_group,
        COUNT(*)                        AS total_clients,
        COUNT(*) FILTER (WHERE b.churn) AS churned_clients
    FROM customers c
    JOIN billing b ON c.customer_id = b.customer_id
    GROUP BY tenure_group
)
SELECT
    tenure_group,
    total_clients,
    churned_clients,
    ROUND(100.0 * churned_clients / total_clients, 2)                AS churn_rate_pct,
    ROUND(100.0 * churned_clients / SUM(churned_clients) OVER (), 2) AS share_of_total_churn_pct
FROM tenure_stats
ORDER BY churn_rate_pct DESC;

-- 4. Рейтинг самых проблемных сегментов (интернет и способ оплаты) --
WITH segment_stats AS (
    SELECT
        s.internet_service,
        b.payment_method,
        COUNT(*)                                                     AS total_clients,
        COUNT(*) FILTER (WHERE b.churn)                              AS churned_clients,
        ROUND(100.0 * COUNT(*) FILTER (WHERE b.churn) / COUNT(*), 2) AS churn_rate_pct,
        SUM(b.monthly_charges) FILTER (WHERE b.churn)                AS lost_mrr
    FROM services s
    JOIN billing b ON s.customer_id = b.customer_id
    GROUP BY s.internet_service, b.payment_method
    HAVING COUNT(*) >= 100
)
SELECT
    DENSE_RANK() OVER (ORDER BY churn_rate_pct DESC) AS churn_rank,
    internet_service,
    payment_method,
    total_clients,
    churned_clients,
    churn_rate_pct,
    lost_mrr
FROM segment_stats
ORDER BY churn_rank;
