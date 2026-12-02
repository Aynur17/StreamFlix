BEGIN;

-- =====================================================
-- GEN-01: Valid genre creation
-- Expected: A valid genre is inserted.
-- =====================================================

INSERT INTO genres (
    genre_name
)
VALUES (
           'Test Fantasy'
       );

DO $$
    BEGIN
        RAISE NOTICE 'GEN-01 PASS: Valid genre inserted successfully.';
    END $$;


-- =====================================================
-- GEN-02: Automatic genre ID generation
-- Expected: genre_id is generated automatically.
-- =====================================================

DO $$
    DECLARE
        generated_id BIGINT;
    BEGIN
        SELECT genre_id
        INTO generated_id
        FROM genres
        WHERE genre_name = 'Test Fantasy';

        IF generated_id IS NULL THEN
            RAISE EXCEPTION 'GEN-02 FAIL: genre_id was not generated.';
        END IF;

        RAISE NOTICE 'GEN-02 PASS: genre_id was automatically generated.';
    END $$;


-- =====================================================
-- GEN-03: Duplicate genre name
-- Expected: An exact duplicate name is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO genres (
                genre_name
            )
            VALUES (
                       'Test Fantasy'
                   );

            RAISE EXCEPTION 'GEN-03 FAIL: Duplicate genre name was accepted.';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'GEN-03 PASS: Duplicate genre name was rejected.';
        END;
    END $$;


-- =====================================================
-- GEN-04: Case-insensitive duplicate genre name
-- Expected: A name differing only by capitalization is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO genres (
                genre_name
            )
            VALUES (
                       'test fantasy'
                   );

            RAISE EXCEPTION 'GEN-04 FAIL: Case-insensitive duplicate was accepted.';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'GEN-04 PASS: Case-insensitive duplicate was rejected.';
        END;
    END $$;


-- =====================================================
-- GEN-05: Leading whitespace
-- Expected: A genre name with leading whitespace is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO genres (
                genre_name
            )
            VALUES (
                       ' Test Leading Space'
                   );

            RAISE EXCEPTION 'GEN-05 FAIL: Leading whitespace was accepted.';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'GEN-05 PASS: Leading whitespace was rejected.';
        END;
    END $$;


-- =====================================================
-- GEN-06: Trailing whitespace
-- Expected: A genre name with trailing whitespace is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO genres (
                genre_name
            )
            VALUES (
                       'Test Trailing Space '
                   );

            RAISE EXCEPTION 'GEN-06 FAIL: Trailing whitespace was accepted.';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'GEN-06 PASS: Trailing whitespace was rejected.';
        END;
    END $$;


-- =====================================================
-- GEN-07: NULL genre name
-- Expected: NULL genre name is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO genres (
                genre_name
            )
            VALUES (
                       NULL
                   );

            RAISE EXCEPTION 'GEN-07 FAIL: NULL genre name was accepted.';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'GEN-07 PASS: NULL genre name was rejected.';
        END;
    END $$;


-- =====================================================
-- GEN-08: Genre name exceeds maximum length
-- Expected: A name longer than 100 characters is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO genres (
                genre_name
            )
            VALUES (
                       REPEAT('A', 101)
                   );

            RAISE EXCEPTION 'GEN-08 FAIL: Genre name exceeding 100 characters was accepted.';

        EXCEPTION
            WHEN string_data_right_truncation THEN
                RAISE NOTICE 'GEN-08 PASS: Genre name exceeding 100 characters was rejected.';
        END;
    END $$;


-- =====================================================
-- GEN-09: Valid genre names with different capitalization
-- Expected: Different genre names are accepted regardless
-- of capitalization in their individual words.
-- =====================================================

INSERT INTO genres (
    genre_name
)
VALUES (
           'Science Fiction'
       );

DO $$
    BEGIN
        RAISE NOTICE 'GEN-09 PASS: Valid genre name with multiple words was accepted.';
    END $$;


-- =====================================================
-- CLEANUP
-- =====================================================

ROLLBACK;