BEGIN;

-- Test 1: Verify that the view exists
SELECT EXISTS (
    SELECT 1
    FROM information_schema.views
    WHERE table_name = 'mid_level_employee_profile_genres_view'
) AS view_exists;


-- Test 2: Verify the expected columns
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'mid_level_employee_profile_genres_view'
ORDER BY ordinal_position;


-- Test 3: Verify that sensitive information is not exposed
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'mid_level_employee_profile_genres_view'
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
        genre_id
    FROM mid_level_employee_profile_genres_view

    EXCEPT

    SELECT
        pg.profile_id,
        p.profile_name,
        pg.genre_id
    FROM profile_genres pg
             LEFT JOIN profiles p
                       ON pg.profile_id = p.profile_id
);


-- Test 5: Verify that all profile-genre associations are represented
(
    SELECT
        pg.profile_id,
        p.profile_name,
        pg.genre_id
    FROM profile_genres pg
             LEFT JOIN profiles p
                       ON pg.profile_id = p.profile_id

    EXCEPT

    SELECT
        profile_id,
        profile_name,
        genre_id
    FROM mid_level_employee_profile_genres_view
);

ROLLBACK;