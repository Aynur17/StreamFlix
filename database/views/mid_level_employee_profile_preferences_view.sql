CREATE OR REPLACE VIEW mid_level_employee_profile_preferences_view AS
SELECT pp.preference_id,
       pp.profile_id,
       p.profile_name,
       pp.preferred_content_type,
       pp.minimum_age_category_id
FROM profile_preferences pp
    LEFT JOIN profiles p
        ON pp.profile_id = p.profile_id;