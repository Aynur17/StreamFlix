CREATE OR REPLACE VIEW senior_employee_payment_view AS
SELECT a.account_id,
       a.email,
       a.account_status,
       s.subscription_id,
       sp.plan_name,
       p.payment_id,
       p.payment_date,
       p.amount,
       p.applied_discount,
       p.payment_status
FROM payments p
    JOIN account_subscriptions s
        ON p.subscription_id = s.subscription_id
    JOIN accounts a
        ON s.account_id = a.account_id
    JOIN subscription_plans sp
        ON s.plan_id = sp.plan_id;