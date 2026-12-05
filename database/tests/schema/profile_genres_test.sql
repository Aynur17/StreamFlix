BEGIN;

-- TEST SETUP
-- Create an account, two profiles and two genres.

INSERT INTO accounts (
    email,
    password_hash
)
VALUES (
           'test_profile_genres@example.com',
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
         WHERE email = 'test_profile_genres@example.com'),
        'Genre Test Profile 1',
        (SELECT age_category_id FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        (SELECT account_id FROM accounts
         WHERE email = 'test_profile_genres@example.com'),
        'Genre Test Profile 2',
        (SELECT age_category_id FROM age_categories
         WHERE category_name = 'AL')
    );

INSERT INTO genres (genre_name)
VALUES
    ('Test Profile Action'),
    ('Test Profile Comedy');

-- PGEN-01: Valid profile-genre association
INSERT INTO profile_genres (profile_id, genre_id)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Genre Test Profile 1'),
           (SELECT genre_id FROM genres
            WHERE genre_name = 'Test Profile Action')
       );
DO $$ BEGIN
    RAISE NOTICE 'PGEN-01 PASS: Valid profile-genre association inserted successfully.';
END $$;

-- PGEN-02: Multiple genres assigned to the same profile
INSERT INTO profile_genres (profile_id, genre_id)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Genre Test Profile 1'),
           (SELECT genre_id FROM genres
            WHERE genre_name = 'Test Profile Comedy')
       );
DO $$ BEGIN
    RAISE NOTICE 'PGEN-02 PASS: Multiple genres were assigned to the same profile.';
END $$;

-- PGEN-03: Same genre assigned to different profiles
INSERT INTO profile_genres (profile_id, genre_id)
VALUES (
           (SELECT profile_id FROM profiles
            WHERE profile_name = 'Genre Test Profile 2'),
           (SELECT genre_id FROM genres
            WHERE genre_name = 'Test Profile Action')
       );
DO $$ BEGIN
    RAISE NOTICE 'PGEN-03 PASS: Same genre was assigned to different profiles.';
END $$;

-- PGEN-04: Duplicate profile-genre association
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_genres (profile_id, genre_id)
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Genre Test Profile 1'),
                       (SELECT genre_id FROM genres
                        WHERE genre_name = 'Test Profile Action')
                   );
            RAISE EXCEPTION 'PGEN-04 FAIL: Duplicate association was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'PGEN-04 PASS: Duplicate profile-genre association was rejected.';
        END;
    END $$;

-- PGEN-05: Nonexistent profile ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_genres (profile_id, genre_id)
            VALUES (
                       -999999,
                       (SELECT genre_id FROM genres
                        WHERE genre_name = 'Test Profile Action')
                   );
            RAISE EXCEPTION 'PGEN-05 FAIL: Nonexistent profile_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'PGEN-05 PASS: Nonexistent profile_id was rejected.';
        END;
    END $$;

-- PGEN-06: Nonexistent genre ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_genres (profile_id, genre_id)
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Genre Test Profile 1'),
                       -999999
                   );
            RAISE EXCEPTION 'PGEN-06 FAIL: Nonexistent genre_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'PGEN-06 PASS: Nonexistent genre_id was rejected.';
        END;
    END $$;

-- PGEN-07: NULL profile ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_genres (profile_id, genre_id)
            VALUES (
                       NULL,
                       (SELECT genre_id FROM genres
                        WHERE genre_name = 'Test Profile Action')
                   );
            RAISE EXCEPTION 'PGEN-07 FAIL: NULL profile_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PGEN-07 PASS: NULL profile_id was rejected.';
        END;
    END $$;

-- PGEN-08: NULL genre ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO profile_genres (profile_id, genre_id)
            VALUES (
                       (SELECT profile_id FROM profiles
                        WHERE profile_name = 'Genre Test Profile 1'),
                       NULL
                   );
            RAISE EXCEPTION 'PGEN-08 FAIL: NULL genre_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PGEN-08 PASS: NULL genre_id was rejected.';
        END;
    END $$;

ROLLBACK;