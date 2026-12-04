BEGIN;

-- =====================================================
-- PQ-01: Valid SD quality
-- Expected: SD is accepted.
-- =====================================================

INSERT INTO playback_qualities (
    quality_name
)
VALUES (
           'SD'
       );

DO $$
    BEGIN
        RAISE NOTICE 'PQ-01 PASS: SD quality inserted successfully.';
    END $$;


-- =====================================================
-- PQ-02: Valid HD quality
-- Expected: HD is accepted.
-- =====================================================

INSERT INTO playback_qualities (
    quality_name
)
VALUES (
           'HD'
       );

DO $$
    BEGIN
        RAISE NOTICE 'PQ-02 PASS: HD quality inserted successfully.';
    END $$;


-- =====================================================
-- PQ-03: Valid UHD quality
-- Expected: UHD is accepted.
-- =====================================================

INSERT INTO playback_qualities (
    quality_name
)
VALUES (
           'UHD'
       );

DO $$
    BEGIN
        RAISE NOTICE 'PQ-03 PASS: UHD quality inserted successfully.';
    END $$;


-- =====================================================
-- PQ-04: Automatic quality ID generation
-- Expected: quality_id is generated automatically.
-- =====================================================

DO $$
    DECLARE
        generated_id BIGINT;
    BEGIN
        SELECT quality_id
        INTO generated_id
        FROM playback_qualities
        WHERE quality_name = 'SD';

        IF generated_id IS NULL THEN
            RAISE EXCEPTION 'PQ-04 FAIL: quality_id was not generated.';
        END IF;

        RAISE NOTICE 'PQ-04 PASS: quality_id was automatically generated.';
    END $$;


-- =====================================================
-- PQ-05: Duplicate quality name
-- Expected: Duplicate quality is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO playback_qualities (
                quality_name
            )
            VALUES (
                       'SD'
                   );

            RAISE EXCEPTION 'PQ-05 FAIL: Duplicate quality name was accepted.';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'PQ-05 PASS: Duplicate quality name was rejected.';
        END;
    END $$;


-- =====================================================
-- PQ-06: Unsupported quality name
-- Expected: Values outside SD, HD and UHD are rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO playback_qualities (
                quality_name
            )
            VALUES (
                       '4K'
                   );

            RAISE EXCEPTION 'PQ-06 FAIL: Unsupported quality name was accepted.';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'PQ-06 PASS: Unsupported quality name was rejected.';
        END;
    END $$;


-- =====================================================
-- PQ-07: NULL quality name
-- Expected: NULL quality name is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO playback_qualities (
                quality_name
            )
            VALUES (
                       NULL
                   );

            RAISE EXCEPTION 'PQ-07 FAIL: NULL quality name was accepted.';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'PQ-07 PASS: NULL quality name was rejected.';
        END;
    END $$;


-- =====================================================
-- PQ-08: Quality name exceeds maximum length
-- Expected: A name longer than 10 characters is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO playback_qualities (
                quality_name
            )
            VALUES (
                       REPEAT('A', 11)
                   );

            RAISE EXCEPTION 'PQ-08 FAIL: Quality name exceeding 10 characters was accepted.';

        EXCEPTION
            WHEN string_data_right_truncation THEN
                RAISE NOTICE 'PQ-08 PASS: Quality name exceeding 10 characters was rejected.';
        END;
    END $$;


-- =====================================================
-- CLEANUP
-- =====================================================

ROLLBACK;