CREATE OR REPLACE VIEW mid_level_employee_account_view AS
SELECT a.account_id,
       a.email,
       a.is_activated,
       a.account_status,
       p.profile_id,
       p.profile_name,
       p.profile_image,
       ac.category_name AS age_category,
       ac.minimum_age
FROM accounts a
    LEFT JOIN profiles p
        ON a.account_id = p.account_id
    LEFT JOIN age_categories ac
        ON p.age_category_id = ac.age_category_id;