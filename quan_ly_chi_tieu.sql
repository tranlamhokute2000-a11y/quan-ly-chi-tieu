CREATE TABLE personal_transactions (
    transaction_id INTEGER PRIMARY KEY CHECK (transaction_id > 0),
    transaction_date DATE NOT NULL CHECK (transaction_date BETWEEN DATE '1901-01-01' AND DATE '9998-12-31'),
    direction VARCHAR(3) NOT NULL CHECK (direction IN ('THU', 'CHI')),
    category VARCHAR(80) NOT NULL CHECK (TRIM(category) <> ''),
    description VARCHAR(255) NOT NULL CHECK (TRIM(description) <> ''),
    account VARCHAR(80),
    amount_vnd BIGINT NOT NULL CHECK (amount_vnd BETWEEN 1 AND 999999999999),
    note VARCHAR(255)
);

WITH monthly_cash_flow AS (
    SELECT EXTRACT(YEAR FROM transaction_date) AS report_year,
           EXTRACT(MONTH FROM transaction_date) AS report_month,
           SUM(CASE WHEN direction = 'THU' THEN amount_vnd ELSE 0 END) AS money_in,
           SUM(CASE WHEN direction = 'CHI' THEN amount_vnd ELSE 0 END) AS money_out
    FROM personal_transactions
    GROUP BY EXTRACT(YEAR FROM transaction_date), EXTRACT(MONTH FROM transaction_date)
)
SELECT report_year, report_month, money_in, money_out, money_in - money_out AS net_cash_flow
FROM monthly_cash_flow
ORDER BY report_year, report_month;
