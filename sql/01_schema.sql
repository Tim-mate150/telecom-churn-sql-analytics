DROP TABLE IF EXISTS billing;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id    TEXT PRIMARY KEY,
    gender         TEXT NOT NULL,
    senior_citizen BOOLEAN NOT NULL,
    partner        BOOLEAN NOT NULL,
    dependents     BOOLEAN NOT NULL,
    tenure         INT NOT NULL CHECK (tenure >= 0)
);

CREATE TABLE services (
    customer_id       TEXT PRIMARY KEY REFERENCES customers(customer_id),
    phone_service     TEXT NOT NULL,
    multiple_lines    TEXT NOT NULL,
    internet_service  TEXT NOT NULL,
    online_security   TEXT NOT NULL,
    online_backup     TEXT NOT NULL,
    device_protection TEXT NOT NULL,
    tech_support      TEXT NOT NULL,
    streaming_tv      TEXT NOT NULL,
    streaming_movies  TEXT NOT NULL
);

CREATE TABLE billing (
    customer_id       TEXT PRIMARY KEY REFERENCES customers(customer_id),
    contract          TEXT NOT NULL,
    paperless_billing BOOLEAN NOT NULL,
    payment_method    TEXT NOT NULL,
    monthly_charges   NUMERIC(10, 2) NOT NULL CHECK (monthly_charges >= 0),
    total_charges     NUMERIC(10, 2),
    churn             BOOLEAN NOT NULL
);

-- Так как в таблице staging_telco все атрибуты имеют тип TEXT, некоторым значениям меняем тип при вставке--

-- 1. Профиль клиентов
INSERT INTO customers (customer_id, gender, senior_citizen, partner, dependents, tenure)
SELECT
    customer_id,
    gender,
    senior_citizen = '1',
    partner = 'Yes',
    dependents = 'Yes',
    tenure::int
FROM staging_telco;

-- 2. Услуги
INSERT INTO services (
    customer_id, phone_service, multiple_lines, internet_service,
    online_security, online_backup, device_protection,
    tech_support, streaming_tv, streaming_movies
)
SELECT
    customer_id, phone_service, multiple_lines, internet_service,
    online_security, online_backup, device_protection,
    tech_support, streaming_tv, streaming_movies
FROM staging_telco;

-- 3. Биллинг
INSERT INTO billing (
    customer_id, contract, paperless_billing, payment_method,
    monthly_charges, total_charges, churn
)
SELECT
    customer_id,
    contract,
    paperless_billing = 'Yes',
    payment_method,
    monthly_charges::numeric(10, 2),
    NULLIF(TRIM(total_charges), '')::numeric(10, 2),
    churn = 'Yes'
FROM staging_telco;
