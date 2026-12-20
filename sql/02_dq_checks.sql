-- 1. Проверка на дубликаты customer_id --
SELECT customer_id, COUNT(*)
FROM staging_telco
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- 2. Поиск пропусков total_charges в billing вместе со сроком жизни клиента tenure из customers --
SELECT b.customer_id, c.tenure FROM billing b
JOIN customers c ON c.customer_id = b.customer_id
WHERE b.total_charges IS NULL;

-- 3. Проверка логических противоречий в services --
SELECT customer_id FROM services s
WHERE s.internet_service = 'No'
AND (s.online_security = 'Yes' OR s.online_backup = 'Yes'
OR s.tech_support = 'Yes' OR s.device_protection = 'Yes'
OR s.streaming_tv = 'Yes' OR s.streaming_movies = 'Yes');

-- 4. Проверка расхождения total_charges и tenure * monthly_charges --
SELECT
    c.customer_id,
    c.tenure,
    b.monthly_charges,
    b.total_charges,
    ROUND(ABS(b.total_charges - c.tenure * b.monthly_charges), 2) AS diff
FROM customers c
JOIN billing b ON c.customer_id = b.customer_id
WHERE c.tenure > 0
ORDER BY diff DESC
LIMIT 5;