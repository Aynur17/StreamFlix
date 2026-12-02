BEGIN;

-- TEST SETUP
-- Create two titles and three playback qualities.

INSERT INTO titles (
    name,
    title_type,
    age_category_id
)
VALUES
    (
        'Test Playback Quality Title 1',
        'FILM',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        'Test Playback Quality Title 2',
        'FILM',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    );

INSERT INTO playback_qualities (quality_name)
VALUES
    ('SD'),
    ('HD'),
    ('UHD');

-- TPQ-01: Valid title-playback quality association
INSERT INTO title_playback_qualities (title_id, quality_id)
VALUES (
           (SELECT title_id FROM titles WHERE name = 'Test Playback Quality Title 1'),
           (SELECT quality_id FROM playback_qualities WHERE quality_name = 'SD')
       );
DO $$ BEGIN
    RAISE NOTICE 'TPQ-01 PASS: Valid title-playback quality association inserted successfully.';
END $$;

-- TPQ-02: Multiple playback qualities assigned to the same title
INSERT INTO title_playback_qualities (title_id, quality_id)
VALUES (
           (SELECT title_id FROM titles WHERE name = 'Test Playback Quality Title 1'),
           (SELECT quality_id FROM playback_qualities WHERE quality_name = 'HD')
       );
DO $$ BEGIN
    RAISE NOTICE 'TPQ-02 PASS: Multiple playback qualities were assigned to the same title.';
END $$;

-- TPQ-03: Same playback quality assigned to different titles
INSERT INTO title_playback_qualities (title_id, quality_id)
VALUES (
           (SELECT title_id FROM titles WHERE name = 'Test Playback Quality Title 2'),
           (SELECT quality_id FROM playback_qualities WHERE quality_name = 'SD')
       );
DO $$ BEGIN
    RAISE NOTICE 'TPQ-03 PASS: Same playback quality was assigned to different titles.';
END $$;

-- TPQ-04: Duplicate title-playback quality association
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_playback_qualities (title_id, quality_id)
            VALUES (
                       (SELECT title_id FROM titles WHERE name = 'Test Playback Quality Title 1'),
                       (SELECT quality_id FROM playback_qualities WHERE quality_name = 'SD')
                   );
            RAISE EXCEPTION 'TPQ-04 FAIL: Duplicate association was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'TPQ-04 PASS: Duplicate title-playback quality association was rejected.';
        END;
    END $$;

-- TPQ-05: Nonexistent title ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_playback_qualities (title_id, quality_id)
            VALUES (
                       -999999,
                       (SELECT quality_id FROM playback_qualities WHERE quality_name = 'SD')
                   );
            RAISE EXCEPTION 'TPQ-05 FAIL: Nonexistent title_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TPQ-05 PASS: Nonexistent title_id was rejected.';
        END;
    END $$;

-- TPQ-06: Nonexistent quality ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_playback_qualities (title_id, quality_id)
            VALUES (
                       (SELECT title_id FROM titles WHERE name = 'Test Playback Quality Title 1'),
                       -999999
                   );
            RAISE EXCEPTION 'TPQ-06 FAIL: Nonexistent quality_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TPQ-06 PASS: Nonexistent quality_id was rejected.';
        END;
    END $$;

-- TPQ-07: NULL title ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_playback_qualities (title_id, quality_id)
            VALUES (
                       NULL,
                       (SELECT quality_id FROM playback_qualities WHERE quality_name = 'SD')
                   );
            RAISE EXCEPTION 'TPQ-07 FAIL: NULL title_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TPQ-07 PASS: NULL title_id was rejected.';
        END;
    END $$;

-- TPQ-08: NULL quality ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_playback_qualities (title_id, quality_id)
            VALUES (
                       (SELECT title_id FROM titles WHERE name = 'Test Playback Quality Title 1'),
                       NULL
                   );
            RAISE EXCEPTION 'TPQ-08 FAIL: NULL quality_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TPQ-08 PASS: NULL quality_id was rejected.';
        END;
    END $$;

ROLLBACK;