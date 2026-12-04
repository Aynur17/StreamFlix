BEGIN;

-- =====================================================
-- TEST SETUP
-- Create two titles and two viewing guidelines.
-- =====================================================

INSERT INTO titles (
    name,
    title_type,
    age_category_id
)
VALUES
    (
        'Test Viewing Guideline Title 1',
        'FILM',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        'Test Viewing Guideline Title 2',
        'FILM',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    );

INSERT INTO viewing_guidelines (
    guideline_name
)
VALUES
    ('Test Violence Guideline'),
    ('Test Fear Guideline');


-- =====================================================
-- TVG-01: Valid title-guideline association
-- Expected: A valid association is inserted.
-- =====================================================

INSERT INTO title_viewing_guidelines (
    title_id,
    guideline_id
)
VALUES (
           (SELECT title_id
            FROM titles
            WHERE name = 'Test Viewing Guideline Title 1'),

           (SELECT guideline_id
            FROM viewing_guidelines
            WHERE guideline_name = 'Test Violence Guideline')
       );

DO $$
    BEGIN
        RAISE NOTICE 'TVG-01 PASS: Valid title-guideline association inserted successfully.';
    END $$;


-- =====================================================
-- TVG-02: Multiple guidelines for the same title
-- Expected: A title can have multiple guidelines.
-- =====================================================

INSERT INTO title_viewing_guidelines (
    title_id,
    guideline_id
)
VALUES (
           (SELECT title_id
            FROM titles
            WHERE name = 'Test Viewing Guideline Title 1'),

           (SELECT guideline_id
            FROM viewing_guidelines
            WHERE guideline_name = 'Test Fear Guideline')
       );

DO $$
    BEGIN
        RAISE NOTICE 'TVG-02 PASS: Multiple guidelines were assigned to the same title.';
    END $$;


-- =====================================================
-- TVG-03: Same guideline assigned to different titles
-- Expected: A guideline can be assigned to multiple titles.
-- =====================================================

INSERT INTO title_viewing_guidelines (
    title_id,
    guideline_id
)
VALUES (
           (SELECT title_id
            FROM titles
            WHERE name = 'Test Viewing Guideline Title 2'),

           (SELECT guideline_id
            FROM viewing_guidelines
            WHERE guideline_name = 'Test Violence Guideline')
       );

DO $$
    BEGIN
        RAISE NOTICE 'TVG-03 PASS: Same guideline was assigned to different titles.';
    END $$;


-- =====================================================
-- TVG-04: Duplicate title-guideline association
-- Expected: Duplicate association is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO title_viewing_guidelines (
                title_id,
                guideline_id
            )
            VALUES (
                       (SELECT title_id
                        FROM titles
                        WHERE name = 'Test Viewing Guideline Title 1'),

                       (SELECT guideline_id
                        FROM viewing_guidelines
                        WHERE guideline_name = 'Test Violence Guideline')
                   );

            RAISE EXCEPTION 'TVG-04 FAIL: Duplicate association was accepted.';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'TVG-04 PASS: Duplicate title-guideline association was rejected.';
        END;
    END $$;


-- =====================================================
-- TVG-05: Nonexistent title ID
-- Expected: Invalid title reference is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO title_viewing_guidelines (
                title_id,
                guideline_id
            )
            VALUES (
                       -999999,
                       (SELECT guideline_id
                        FROM viewing_guidelines
                        WHERE guideline_name = 'Test Violence Guideline')
                   );

            RAISE EXCEPTION 'TVG-05 FAIL: Nonexistent title_id was accepted.';

        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TVG-05 PASS: Nonexistent title_id was rejected.';
        END;
    END $$;


-- =====================================================
-- TVG-06: Nonexistent guideline ID
-- Expected: Invalid guideline reference is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO title_viewing_guidelines (
                title_id,
                guideline_id
            )
            VALUES (
                       (SELECT title_id
                        FROM titles
                        WHERE name = 'Test Viewing Guideline Title 1'),
                       -999999
                   );

            RAISE EXCEPTION 'TVG-06 FAIL: Nonexistent guideline_id was accepted.';

        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TVG-06 PASS: Nonexistent guideline_id was rejected.';
        END;
    END $$;


-- =====================================================
-- TVG-07: NULL title ID
-- Expected: NULL title_id is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO title_viewing_guidelines (
                title_id,
                guideline_id
            )
            VALUES (
                       NULL,
                       (SELECT guideline_id
                        FROM viewing_guidelines
                        WHERE guideline_name = 'Test Violence Guideline')
                   );

            RAISE EXCEPTION 'TVG-07 FAIL: NULL title_id was accepted.';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TVG-07 PASS: NULL title_id was rejected.';
        END;
    END $$;


-- =====================================================
-- TVG-08: NULL guideline ID
-- Expected: NULL guideline_id is rejected.
-- =====================================================

DO $$
    BEGIN
        BEGIN
            INSERT INTO title_viewing_guidelines (
                title_id,
                guideline_id
            )
            VALUES (
                       (SELECT title_id
                        FROM titles
                        WHERE name = 'Test Viewing Guideline Title 1'),
                       NULL
                   );

            RAISE EXCEPTION 'TVG-08 FAIL: NULL guideline_id was accepted.';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TVG-08 PASS: NULL guideline_id was rejected.';
        END;
    END $$;


-- =====================================================
-- CLEANUP
-- =====================================================

ROLLBACK;