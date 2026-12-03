BEGIN;

-- =====================================================
-- VG-01: Valid viewing guideline creation
-- Expected: A valid viewing guideline is inserted.
-- =====================================================

INSERT INTO viewing_guidelines (
    guideline_name,
    description
)
VALUES (
           'Test Violence',
           'Test description for violence.'
       );

DO $$
    BEGIN
        RAISE NOTICE 'VG-01 PASS: Valid viewing guideline inserted successfully.';
    END $$;


-- =====================================================
-- VG-02: Automatic guideline ID generation
-- Expected: guideline_id is generated automatically.
-- =====================================================

DO $$
    DECLARE
        generated_id BIGINT;
    BEGIN
        SELECT guideline_id
        INTO generated_id
        FROM viewing_guidelines
        WHERE guideline_name = 'Test Violence';

        IF generated_id IS NULL THEN
            RAISE EXCEPTION 'VG-02 FAIL: guideline_id was not generated.';
        END IF;

        RAISE NOTICE 'VG-02 PASS: guideline_id was automatically generated.';
    END $$;


-- =====================================================
-- VG-03: NULL description
-- Expected: A guideline without a description is accepted.
-- =====================================================

INSERT INTO viewing_guidelines (
    guideline_name
)
VALUES (
           'Test Fear'
       );

DO $$
    BEGIN
        RAISE NOTICE 'VG-03 PASS: NULL description was allowed.';
    END $$;


-- =====================================================
-- VG-04: Duplicate guideline name
-- Expected: An exact duplicate name is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO viewing_guidelines (
                guideline_name,
                description
            )
            VALUES (
                       'Test Violence',
                       'Duplicate guideline.'
                   );

            RAISE EXCEPTION 'VG-04 FAIL: Duplicate guideline name was accepted.';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'VG-04 PASS: Duplicate guideline name was rejected.';
        END;
    END $$;


-- =====================================================
-- VG-05: Case-insensitive duplicate guideline name
-- Expected: A name differing only by capitalization is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO viewing_guidelines (
                guideline_name
            )
            VALUES (
                       'test violence'
                   );

            RAISE EXCEPTION 'VG-05 FAIL: Case-insensitive duplicate was accepted.';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'VG-05 PASS: Case-insensitive duplicate was rejected.';
        END;
    END $$;


-- =====================================================
-- VG-06: Leading whitespace
-- Expected: A guideline name with leading whitespace is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO viewing_guidelines (
                guideline_name
            )
            VALUES (
                       ' Test Leading Space'
                   );

            RAISE EXCEPTION 'VG-06 FAIL: Leading whitespace was accepted.';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'VG-06 PASS: Leading whitespace was rejected.';
        END;
    END $$;


-- =====================================================
-- VG-07: Trailing whitespace
-- Expected: A guideline name with trailing whitespace is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO viewing_guidelines (
                guideline_name
            )
            VALUES (
                       'Test Trailing Space '
                   );

            RAISE EXCEPTION 'VG-07 FAIL: Trailing whitespace was accepted.';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'VG-07 PASS: Trailing whitespace was rejected.';
        END;
    END $$;


-- =====================================================
-- VG-08: NULL guideline name
-- Expected: NULL guideline name is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO viewing_guidelines (
                guideline_name
            )
            VALUES (
                       NULL
                   );

            RAISE EXCEPTION 'VG-08 FAIL: NULL guideline name was accepted.';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VG-08 PASS: NULL guideline name was rejected.';
        END;
    END $$;


-- =====================================================
-- VG-09: Guideline name exceeds maximum length
-- Expected: A name longer than 100 characters is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO viewing_guidelines (
                guideline_name
            )
            VALUES (
                       REPEAT('A', 101)
                   );

            RAISE EXCEPTION 'VG-09 FAIL: Guideline name exceeding 100 characters was accepted.';

        EXCEPTION
            WHEN string_data_right_truncation THEN
                RAISE NOTICE 'VG-09 PASS: Guideline name exceeding 100 characters was rejected.';
        END;
    END $$;


-- =====================================================
-- CLEANUP
-- =====================================================

ROLLBACK;