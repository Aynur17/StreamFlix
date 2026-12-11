CREATE OR REPLACE VIEW senior_employee_subscription_view AS
SELECT a.account_id,
       a.email,
       a.account_status,
       s.subscription_id,
       s.plan_id,
       sp.plan_name,
       sp.monthly_price,
       s.start_date,
       s.end_date,
       s.subscription_status
FROM account_subscriptions s
    JOIN accounts a
        ON s.account_id = a.account_id
    JOIN subscription_plans sp
        ON s.plan_id = sp.plan_id;