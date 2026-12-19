BEGIN;

-- Test 1: Verify that the view exists
SELECT EXISTS (
    SELECT 1
    FROM information_schema.views
    WHERE table_name = 'mid_level_employee_profile_viewing_guidelines_view'
) AS view_exists;


-- Test 2: Verify the expected columns
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'mid_level_employee_profile_viewing_guidelines_view'
ORDER BY ordinal_position;


-- Test 3: Verify that sensitive information is not exposed
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'mid_level_employee_profile_viewing_guidelines_view'
  AND column_name IN (
                      'password_hash',
                      'failed_login_attempts',
                      'blocked_until',
                      'email',
                      'payment_id',
                      'subscription_id'
    );


-- Test 4: Verify that the view matches the underlying tables
(
    SELECT
        profile_id,
        profile_name,
        guideline_id,
        is_excluded
    FROM mid_level_employee_profile_viewing_guidelines_view

    EXCEPT

    SELECT
        pvg.profile_id,
        p.profile_name,
        pvg.guideline_id,
        pvg.is_excluded
    FROM profile_viewing_guidelines pvg
             LEFT JOIN profiles p
                       ON pvg.profile_id = p.profile_id
);


-- Test 5: Verify that all viewing guideline associations are represented
(
    SELECT
        pvg.profile_id,
        p.profile_name,
        pvg.guideline_id,
        pvg.is_excluded
    FROM profile_viewing_guidelines pvg
             LEFT JOIN profiles p
                       ON pvg.profile_id = p.profile_id

    EXCEPT

    SELECT
        profile_id,
        profile_name,
        guideline_id,
        is_excluded
    FROM mid_level_employee_profile_viewing_guidelines_view
);

ROLLBACK;