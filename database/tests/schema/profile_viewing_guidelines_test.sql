BEGIN;

-- TEST SETUP
-- Create two accounts, profiles and viewing guidelines.

INSERT INTO accounts (
    email,
    password_hash
)
VALUES (
           'test_profile_viewing_guidelines@example.com',
           'test_password_hash'
       );

INSERT INTO profiles (
    account_id,
    profile_name,
    age_category_id
)
VALUES
    (
        (SELECT account_id FROM accounts
         WHERE email = 'test_profile_viewing_guidelines@example.com'),
        'Guideline Test Profile 1',
        (SELECT age_category_id FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        (SELECT account_id FROM accounts
         WHERE email = 'test_profile_viewing_guidelines@example.com'),
        'Guideline Test Profile 2',
        (SELECT age_category_id FROM age_categories
         WHERE category_name = 'AL')
    );

INSERT INTO viewing_guidelines (guideline_name)
VALUES
    ('Test Profile Violence'),
    ('Test Profile Fear');

-- PVG-01: Valid profile-guideline association
INSERT INTO profile_viewing_guidelines (
    profile_id,
    guideline_id
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Guideline Test Profile 1'),
           (SELECT guideline_id FROM viewing_guidelines
            WHERE guideline_name = 'Test Profile Violence')
       );
DO $$ BEGIN
    RAISE NOTICE 'PVG-01 PASS: Valid profile-guideline association inserted successfully.';
END $$;

-- PVG-02: Default exclusion setting
DO $$
    BEGIN
        IF (
               SELECT is_excluded
               FROM profile_viewing_guidelines
               WHERE profile_id = (
                   SELECT profile_id FROM profiles
                   WHERE profile_name = 'Guideline Test Profile 1'
               )
                 AND guideline_id = (
                   SELECT guideline_id FROM viewing_guidelines
                   WHERE guideline_name = 'Test Profile Violence'
               )
           ) = TRUE THEN
            RAISE NOTICE 'PVG-02 PASS: Default is_excluded value is TRUE.';
        ELSE
            RAISE EXCEPTION 'PVG-02 FAIL: Default is_excluded value was not TRUE.';
        END IF;
    END $$;

-- PVG-03: Explicitly include a viewing guideline
INSERT INTO profile_viewing_guidelines (
    profile_id,
    guideline_id,
    is_excluded
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Guideline Test Profile 1'),
           (SELECT guideline_id FROM viewing_guidelines
            WHERE guideline_name = 'Test Profile Fear'),
           FALSE
       );
DO $$ BEGIN
    RAISE NOTICE 'PVG-03 PASS: Explicit FALSE exclusion setting accepted.';
END $$;

-- PVG-04: Same guideline assigned to different profiles
INSERT INTO profile_viewing_guidelines (
    profile_id,
    guideline_id
)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Guideline Test Profile 2'),
           (SELECT guideline_id FROM viewing_guidelines
            WHERE guideline_name = 'Test Profile Violence')
       );
DO $$ BEGIN
    RAISE NOTICE 'PVG-04 PASS: Same guideline was assigned to different profiles.';
END $$;

-- PVG-05: Duplicate profile-guideline association
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_viewing_guidelines (
                profile_id,
                guideline_id
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Guideline Test Profile 1'),
                       (SELECT guideline_id FROM viewing_guidelines
                        WHERE guideline_name = 'Test Profile Violence')
                   );
            RAISE EXCEPTION 'PVG-05 FAIL: Duplicate association was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'PVG-05 PASS: Duplicate profile-guideline association was rejected.';
        END;
    END $$;

-- PVG-06: Nonexistent profile ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_viewing_guidelines (
                profile_id,
                guideline_id
            )
            VALUES (
                       -999999,
                       (SELECT guideline_id FROM viewing_guidelines
                        WHERE guideline_name = 'Test Profile Violence')
                   );
            RAISE EXCEPTION 'PVG-06 FAIL: Nonexistent profile_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'PVG-06 PASS: Nonexistent profile_id was rejected.';
        END;
    END $$;

-- PVG-07: Nonexistent guideline ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_viewing_guidelines (
                profile_id,
                guideline_id
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Guideline Test Profile 1'),
                       -999999
                   );
            RAISE EXCEPTION 'PVG-07 FAIL: Nonexistent guideline_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'PVG-07 PASS: Nonexistent guideline_id was rejected.';
        END;
    END $$;

-- PVG-08: NULL profile ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_viewing_guidelines (
                profile_id,
                guideline_id
            )
            VALUES (
                       NULL,
                       (SELECT guideline_id FROM viewing_guidelines
                        WHERE guideline_name = 'Test Profile Violence')
                   );
            RAISE EXCEPTION 'PVG-08 FAIL: NULL profile_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PVG-08 PASS: NULL profile_id was rejected.';
        END;
    END $$;

-- PVG-09: NULL guideline ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_viewing_guidelines (
                profile_id,
                guideline_id
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Guideline Test Profile 1'),
                       NULL
                   );
            RAISE EXCEPTION 'PVG-09 FAIL: NULL guideline_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PVG-09 PASS: NULL guideline_id was rejected.';
        END;
    END $$;

-- PVG-10: NULL exclusion setting
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_viewing_guidelines (
                profile_id,
                guideline_id,
                is_excluded
            )
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Guideline Test Profile 2'),
                       (SELECT guideline_id FROM viewing_guidelines
                        WHERE guideline_name = 'Test Profile Fear'),
                       NULL
                   );
            RAISE EXCEPTION 'PVG-10 FAIL: NULL is_excluded was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PVG-10 PASS: NULL is_excluded was rejected.';
        END;
    END $$;

ROLLBACK;