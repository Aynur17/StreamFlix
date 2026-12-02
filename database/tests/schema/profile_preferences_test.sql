BEGIN;

-- TEST SETUP
-- Create an account and five profiles for testing.

INSERT INTO accounts (
    email,
    password_hash
)
VALUES (
           'test_profile_preferences@example.com',
           'test_password_hash'
       );

INSERT INTO profiles (
    account_id,
    profile_name,
    age_category_id
)
VALUES
    (
        (SELECT account_id
         FROM accounts
         WHERE email = 'test_profile_preferences@example.com'),
        'Preference Test Profile 1',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        (SELECT account_id
         FROM accounts
         WHERE email = 'test_profile_preferences@example.com'),
        'Preference Test Profile 2',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        (SELECT account_id
         FROM accounts
         WHERE email = 'test_profile_preferences@example.com'),
        'Preference Test Profile 3',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        (SELECT account_id
         FROM accounts
         WHERE email = 'test_profile_preferences@example.com'),
        'Preference Test Profile 4',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        (SELECT account_id
         FROM accounts
         WHERE email = 'test_profile_preferences@example.com'),
        'Preference Test Profile 5',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    );

-- PP-01: Valid preference creation
INSERT INTO profile_preferences (
    profile_id,
    preferred_content_type,
    minimum_age_category_id
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Preference Test Profile 1'),
           'FILM',
           (SELECT age_category_id FROM age_categories
            WHERE category_name = '12')
       );
DO $$ BEGIN
    RAISE NOTICE 'PP-01 PASS: Valid profile preference created successfully.';
END $$;

-- PP-02: Automatic preference ID generation
DO $$
    BEGIN
        IF (
            SELECT preference_id
            FROM profile_preferences
            WHERE profile_id = (
                SELECT profile_id FROM profiles
                WHERE profile_name = 'Preference Test Profile 1'
            )
        ) IS NOT NULL THEN
            RAISE NOTICE 'PP-02 PASS: Preference ID generated automatically.';
        ELSE
            RAISE EXCEPTION 'PP-02 FAIL: Preference ID was not generated.';
        END IF;
    END $$;

-- PP-03: Default content type and optional minimum age
INSERT INTO profile_preferences (profile_id)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Preference Test Profile 2')
       );

DO $$
    BEGIN
        IF (
            SELECT preferred_content_type = 'BOTH'
                       AND minimum_age_category_id IS NULL
            FROM profile_preferences
            WHERE profile_id = (
                SELECT profile_id FROM profiles
                WHERE profile_name = 'Preference Test Profile 2'
            )
        ) THEN
            RAISE NOTICE 'PP-03 PASS: Default content type and NULL minimum age applied correctly.';
        ELSE
            RAISE EXCEPTION 'PP-03 FAIL: Default values were not applied correctly.';
        END IF;
    END $$;

-- PP-04: SERIES content type accepted
INSERT INTO profile_preferences (
    profile_id,
    preferred_content_type
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Preference Test Profile 3'),
           'SERIES'
       );
DO $$ BEGIN
    RAISE NOTICE 'PP-04 PASS: SERIES content type accepted.';
END $$;

-- PP-05: Explicit BOTH content type accepted
INSERT INTO profile_preferences (
    profile_id,
    preferred_content_type
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Preference Test Profile 4'),
           'BOTH'
       );
DO $$ BEGIN
    RAISE NOTICE 'PP-05 PASS: Explicit BOTH content type accepted.';
END $$;

-- PP-06: Duplicate profile preference
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_preferences (profile_id)
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Preference Test Profile 1')
                   );
            RAISE EXCEPTION 'PP-06 FAIL: Duplicate profile preference was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'PP-06 PASS: Duplicate profile preference was rejected.';
        END;
    END $$;

-- PP-07: Invalid preferred content type
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_preferences (
                profile_id,
                preferred_content_type
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Preference Test Profile 5'),
                       'OTHER'
                   );
            RAISE EXCEPTION 'PP-07 FAIL: Invalid content type was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'PP-07 PASS: Invalid content type was rejected.';
        END;
    END $$;

-- PP-08: NULL preferred content type
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_preferences (
                profile_id,
                preferred_content_type
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Preference Test Profile 5'),
                       NULL
                   );
            RAISE EXCEPTION 'PP-08 FAIL: NULL content type was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PP-08 PASS: NULL content type was rejected.';
        END;
    END $$;

-- PP-09: Nonexistent profile ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_preferences (profile_id)
            VALUES (-999999);
            RAISE EXCEPTION 'PP-09 FAIL: Nonexistent profile_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'PP-09 PASS: Nonexistent profile_id was rejected.';
        END;
    END $$;

-- PP-10: Nonexistent minimum age category ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_preferences (
                profile_id,
                minimum_age_category_id
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Preference Test Profile 5'),
                       -999999
                   );
            RAISE EXCEPTION 'PP-10 FAIL: Nonexistent age category ID was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'PP-10 PASS: Nonexistent age category ID was rejected.';
        END;
    END $$;

-- PP-11: NULL profile ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_preferences (profile_id)
            VALUES (NULL);
            RAISE EXCEPTION 'PP-11 FAIL: NULL profile_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PP-11 PASS: NULL profile_id was rejected.';
        END;
    END $$;

-- PP-12: Explicit NULL minimum age category
INSERT INTO profile_preferences (
    profile_id,
    minimum_age_category_id
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Preference Test Profile 5'),
           NULL
       );
DO $$ BEGIN
    RAISE NOTICE 'PP-12 PASS: Explicit NULL minimum age category accepted.';
END $$;

ROLLBACK;