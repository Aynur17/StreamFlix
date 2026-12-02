BEGIN;

-- TEST SETUP
-- Create two titles and two genres.

INSERT INTO titles (
    name,
    title_type,
    age_category_id
)
VALUES
    (
        'Test Title Genre Title 1',
        'FILM',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    ),
    (
        'Test Title Genre Title 2',
        'FILM',
        (SELECT age_category_id
         FROM age_categories
         WHERE category_name = 'AL')
    );

INSERT INTO genres (
    genre_name
)
VALUES
    ('Test Action Genre'),
    ('Test Drama Genre');

-- TG-01: Valid title-genre association
INSERT INTO title_genres (title_id, genre_id)
VALUES (
           (SELECT title_id FROM titles WHERE name = 'Test Title Genre Title 1'),
           (SELECT genre_id FROM genres WHERE genre_name = 'Test Action Genre')
       );
DO $$ BEGIN
    RAISE NOTICE 'TG-01 PASS: Valid title-genre association inserted successfully.';
END $$;

-- TG-02: Multiple genres assigned to the same title
INSERT INTO title_genres (title_id, genre_id)
VALUES (
           (SELECT title_id FROM titles WHERE name = 'Test Title Genre Title 1'),
           (SELECT genre_id FROM genres WHERE genre_name = 'Test Drama Genre')
       );
DO $$ BEGIN
    RAISE NOTICE 'TG-02 PASS: Multiple genres were assigned to the same title.';
END $$;

-- TG-03: Same genre assigned to different titles
INSERT INTO title_genres (title_id, genre_id)
VALUES (
           (SELECT title_id FROM titles WHERE name = 'Test Title Genre Title 2'),
           (SELECT genre_id FROM genres WHERE genre_name = 'Test Action Genre')
       );
DO $$ BEGIN
    RAISE NOTICE 'TG-03 PASS: Same genre was assigned to different titles.';
END $$;

-- TG-04: Duplicate title-genre association
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_genres (title_id, genre_id)
            VALUES (
                       (SELECT title_id FROM titles WHERE name = 'Test Title Genre Title 1'),
                       (SELECT genre_id FROM genres WHERE genre_name = 'Test Action Genre')
                   );
            RAISE EXCEPTION 'TG-04 FAIL: Duplicate association was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'TG-04 PASS: Duplicate title-genre association was rejected.';
        END;
    END $$;

-- TG-05: Nonexistent title ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_genres (title_id, genre_id)
            VALUES (
                       -999999,
                       (SELECT genre_id FROM genres WHERE genre_name = 'Test Action Genre')
                   );
            RAISE EXCEPTION 'TG-05 FAIL: Nonexistent title_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TG-05 PASS: Nonexistent title_id was rejected.';
        END;
    END $$;

-- TG-06: Nonexistent genre ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_genres (title_id, genre_id)
            VALUES (
                       (SELECT title_id FROM titles WHERE name = 'Test Title Genre Title 1'),
                       -999999
                   );
            RAISE EXCEPTION 'TG-06 FAIL: Nonexistent genre_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TG-06 PASS: Nonexistent genre_id was rejected.';
        END;
    END $$;

-- TG-07: NULL title ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_genres (title_id, genre_id)
            VALUES (
                       NULL,
                       (SELECT genre_id FROM genres WHERE genre_name = 'Test Action Genre')
                   );
            RAISE EXCEPTION 'TG-07 FAIL: NULL title_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TG-07 PASS: NULL title_id was rejected.';
        END;
    END $$;

-- TG-08: NULL genre ID
DO $$
    BEGIN
        BEGIN
            INSERT INTO title_genres (title_id, genre_id)
            VALUES (
                       (SELECT title_id FROM titles WHERE name = 'Test Title Genre Title 1'),
                       NULL
                   );
            RAISE EXCEPTION 'TG-08 FAIL: NULL genre_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TG-08 PASS: NULL genre_id was rejected.';
        END;
    END $$;

ROLLBACK;