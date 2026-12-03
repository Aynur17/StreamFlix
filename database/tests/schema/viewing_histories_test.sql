BEGIN;

DO $$
    DECLARE
        v_account_id BIGINT;
        v_age_category_id BIGINT;
        v_profile_id BIGINT;
        v_film_id BIGINT;
        v_series_id BIGINT;
        v_season_id BIGINT;
        v_episode_id BIGINT;
        v_viewing_id BIGINT;
        v_default_record viewing_histories%ROWTYPE;
    BEGIN
        -- Prepare test data
        SELECT age_category_id
        INTO v_age_category_id
        FROM age_categories
        WHERE category_name = 'AL';

        INSERT INTO accounts (email, password_hash)
        VALUES ('vh_test@example.com', 'test_hash')
        RETURNING account_id INTO v_account_id;

        INSERT INTO profiles (account_id, profile_name, age_category_id)
        VALUES (v_account_id, 'Viewing History Test', v_age_category_id)
        RETURNING profile_id INTO v_profile_id;

        INSERT INTO titles (name, title_type, age_category_id)
        VALUES ('VH Test Film', 'FILM', v_age_category_id)
        RETURNING title_id INTO v_film_id;

        INSERT INTO titles (name, title_type, age_category_id)
        VALUES ('VH Test Series', 'SERIES', v_age_category_id)
        RETURNING title_id INTO v_series_id;

        INSERT INTO series (title_id)
        VALUES (v_series_id);

        INSERT INTO seasons (series_id, season_number)
        VALUES (v_series_id, 1)
        RETURNING season_id INTO v_season_id;

        INSERT INTO episodes (
            season_id,
            episode_number,
            name,
            duration_in_seconds
        )
        VALUES (
                   v_season_id,
                   1,
                   'VH Test Episode',
                   1800
               )
        RETURNING episode_id INTO v_episode_id;

        -- VH-01: A valid viewing history record can be inserted.
        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            started_at,
            duration_watched
        )
        VALUES (
                   v_profile_id,
                   v_film_id,
                   CURRENT_TIMESTAMP,
                   300
               )
        RETURNING viewing_id INTO v_viewing_id;

        RAISE NOTICE 'VH-01 PASS: Valid viewing history record inserted.';

        -- VH-02: The primary key is generated automatically.
        IF v_viewing_id IS NOT NULL AND v_viewing_id > 0 THEN
            RAISE NOTICE 'VH-02 PASS: Viewing ID generated automatically.';
        ELSE
            RAISE EXCEPTION 'VH-02 FAIL: Viewing ID was not generated.';
        END IF;

        -- VH-03: Default values are applied correctly.
        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            duration_watched
        )
        VALUES (
                   v_profile_id,
                   v_film_id,
                   0
               )
        RETURNING * INTO v_default_record;

        IF v_default_record.started_at IS NOT NULL
            AND v_default_record.last_position = 0
            AND v_default_record.is_completed = FALSE
            AND v_default_record.auto_continued = TRUE
        THEN
            RAISE NOTICE 'VH-03 PASS: Default values applied correctly.';
        ELSE
            RAISE EXCEPTION 'VH-03 FAIL: Default values are incorrect.';
        END IF;

        -- VH-04: A viewing history record can have a NULL episode_id.
        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            episode_id,
            started_at,
            duration_watched
        )
        VALUES (
                   v_profile_id,
                   v_film_id,
                   NULL,
                   CURRENT_TIMESTAMP,
                   100
               );

        RAISE NOTICE 'VH-04 PASS: NULL episode_id is accepted.';

        -- VH-05: A valid episode can be referenced.
        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            episode_id,
            started_at,
            duration_watched
        )
        VALUES (
                   v_profile_id,
                   v_series_id,
                   v_episode_id,
                   CURRENT_TIMESTAMP,
                   600
               );

        RAISE NOTICE 'VH-05 PASS: Valid episode reference accepted.';

        -- VH-06: An invalid profile_id is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       -1, v_film_id, CURRENT_TIMESTAMP, 100
                   );

            RAISE EXCEPTION 'VH-06 FAIL: Invalid profile_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'VH-06 PASS: Invalid profile_id rejected.';
        END;

        -- VH-07: An invalid title_id is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       v_profile_id, -1, CURRENT_TIMESTAMP, 100
                   );

            RAISE EXCEPTION 'VH-07 FAIL: Invalid title_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'VH-07 PASS: Invalid title_id rejected.';
        END;

        -- VH-08: An invalid episode_id is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, episode_id,
                started_at, duration_watched
            )
            VALUES (
                       v_profile_id, v_series_id, -1,
                       CURRENT_TIMESTAMP, 100
                   );

            RAISE EXCEPTION 'VH-08 FAIL: Invalid episode_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'VH-08 PASS: Invalid episode_id rejected.';
        END;

        -- VH-09: A NULL profile_id is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       NULL, v_film_id, CURRENT_TIMESTAMP, 100
                   );

            RAISE EXCEPTION 'VH-09 FAIL: NULL profile_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-09 PASS: NULL profile_id rejected.';
        END;

        -- VH-10: A NULL title_id is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       v_profile_id, NULL, CURRENT_TIMESTAMP, 100
                   );

            RAISE EXCEPTION 'VH-10 FAIL: NULL title_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-10 PASS: NULL title_id rejected.';
        END;

        -- VH-11: A NULL started_at is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       v_profile_id, v_film_id, NULL, 100
                   );

            RAISE EXCEPTION 'VH-11 FAIL: NULL started_at was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-11 PASS: NULL started_at rejected.';
        END;

        -- VH-12: A NULL duration_watched is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       v_profile_id, v_film_id, CURRENT_TIMESTAMP, NULL
                   );

            RAISE EXCEPTION 'VH-12 FAIL: NULL duration_watched was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-12 PASS: NULL duration_watched rejected.';
        END;

        -- VH-13: A negative duration_watched is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at, duration_watched
            )
            VALUES (
                       v_profile_id, v_film_id, CURRENT_TIMESTAMP, -1
                   );

            RAISE EXCEPTION 'VH-13 FAIL: Negative duration_watched was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'VH-13 PASS: Negative duration_watched rejected.';
        END;

        -- VH-14: A NULL last_position is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at,
                duration_watched, last_position
            )
            VALUES (
                       v_profile_id, v_film_id, CURRENT_TIMESTAMP, 100, NULL
                   );

            RAISE EXCEPTION 'VH-14 FAIL: NULL last_position was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-14 PASS: NULL last_position rejected.';
        END;

        -- VH-15: A negative last_position is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at,
                duration_watched, last_position
            )
            VALUES (
                       v_profile_id, v_film_id, CURRENT_TIMESTAMP, 100, -1
                   );

            RAISE EXCEPTION 'VH-15 FAIL: Negative last_position was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'VH-15 PASS: Negative last_position rejected.';
        END;

        -- VH-16: A NULL is_completed value is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at,
                duration_watched, is_completed
            )
            VALUES (
                       v_profile_id, v_film_id, CURRENT_TIMESTAMP, 100, NULL
                   );

            RAISE EXCEPTION 'VH-16 FAIL: NULL is_completed was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-16 PASS: NULL is_completed rejected.';
        END;

        -- VH-17: A NULL auto_continued value is rejected.
        BEGIN
            INSERT INTO viewing_histories (
                profile_id, title_id, started_at,
                duration_watched, auto_continued
            )
            VALUES (
                       v_profile_id, v_film_id, CURRENT_TIMESTAMP, 100, NULL
                   );

            RAISE EXCEPTION 'VH-17 FAIL: NULL auto_continued was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'VH-17 PASS: NULL auto_continued rejected.';
        END;

    END $$;

ROLLBACK;