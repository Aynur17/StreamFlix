CREATE OR REPLACE VIEW mid_level_employee_profile_viewing_guidelines_view AS
SELECT pvg.profile_id,
       p.profile_name,
       pvg.guideline_id,
       pvg.is_excluded
FROM profile_viewing_guidelines pvg
    LEFT JOIN profiles p
        ON pvg.profile_id = p.profile_id;