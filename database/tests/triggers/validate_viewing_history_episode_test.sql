/*Purpose:
    Verify that an episode referenced by a viewing history
    belongs to the series identified by title_id.*/

BEGIN;

DO $$
    DECLARE
        v_account_id BIGINT;
        v_age_category_id BIGINT;
        v_profile_id BIGINT;

        v_series_1_id BIGINT;
        v_series_2_id BIGINT;

        v_season_1_id BIGINT;
        v_season_2_id BIGINT;

        v_episode_1_id BIGINT;
        v_episode_2_id BIGINT;

        v_film_id BIGINT;
        v_viewing_id BIGINT;

        v_exception_caught BOOLEAN;
    BEGIN

        ------------------------------------------------------------
        -- PREPARE TEST DATA
        ------------------------------------------------------------

        SELECT age_category_id
        INTO v_age_category_id
        FROM age_categories
        WHERE category_name = 'AL';

        IF v_age_category_id IS NULL THEN
            RAISE EXCEPTION
                'TEST SETUP FAIL: Age category AL was not found.';
        END IF;

        -- Create test account.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'episode_integrity_test_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_account_id;

        -- Create test profile.
        INSERT INTO profiles (
            account_id,
            profile_name,
            age_category_id
        )
        VALUES (
                   v_account_id,
                   'Episode Integrity Test',
                   v_age_category_id
               )
        RETURNING profile_id INTO v_profile_id;

        -- Create two test series.
        INSERT INTO titles (
            name,
            title_type,
            age_category_id
        )
        VALUES (
                   'Episode Integrity Series 1',
                   'SERIES',
                   v_age_category_id
               )
        RETURNING title_id INTO v_series_1_id;

        INSERT INTO series (
            title_id
        )
        VALUES (
                   v_series_1_id
               );

        INSERT INTO titles (
            name,
            title_type,
            age_category_id
        )
        VALUES (
                   'Episode Integrity Series 2',
                   'SERIES',
                   v_age_category_id
               )
        RETURNING title_id INTO v_series_2_id;

        INSERT INTO series (
            title_id
        )
        VALUES (
                   v_series_2_id
               );

        -- Create one season for each series.
        INSERT INTO seasons (
            series_id,
            season_number
        )
        VALUES (
                   v_series_1_id,
                   1
               )
        RETURNING season_id INTO v_season_1_id;

        INSERT INTO seasons (
            series_id,
            season_number
        )
        VALUES (
                   v_series_2_id,
                   1
               )
        RETURNING season_id INTO v_season_2_id;

        -- Create one episode for each series.
        INSERT INTO episodes (
            season_id,
            episode_number,
            name,
            duration_in_seconds
        )
        VALUES (
                   v_season_1_id,
                   1,
                   'Episode Integrity Test Episode 1',
                   1800
               )
        RETURNING episode_id INTO v_episode_1_id;

        INSERT INTO episodes (
            season_id,
            episode_number,
            name,
            duration_in_seconds
        )
        VALUES (
                   v_season_2_id,
                   1,
                   'Episode Integrity Test Episode 2',
                   1800
               )
        RETURNING episode_id INTO v_episode_2_id;

        -- Create a test film.
        INSERT INTO titles (
            name,
            title_type,
            age_category_id
        )
        VALUES (
                   'Episode Integrity Test Film',
                   'FILM',
                   v_age_category_id
               )
        RETURNING title_id INTO v_film_id;

        ------------------------------------------------------------
        -- VH-INT-01
        -- Valid episode-series association is accepted.
        ------------------------------------------------------------

        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            episode_id,
            duration_watched,
            is_completed
        )
        VALUES (
                   v_profile_id,
                   v_series_1_id,
                   v_episode_1_id,
                   300,
                   FALSE
               )
        RETURNING viewing_id INTO v_viewing_id;

        IF v_viewing_id IS NOT NULL THEN
            RAISE NOTICE
                'VH-INT-01 PASS: Valid episode-series association accepted.';
        ELSE
            RAISE EXCEPTION
                'VH-INT-01 FAIL: Valid association was not inserted.';
        END IF;

        ------------------------------------------------------------
        -- VH-INT-02
        -- Film viewing history with NULL episode is accepted.
        ------------------------------------------------------------

        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            episode_id,
            duration_watched,
            is_completed
        )
        VALUES (
                   v_profile_id,
                   v_film_id,
                   NULL,
                   300,
                   FALSE
               );

        RAISE NOTICE
            'VH-INT-02 PASS: Film viewing history with NULL episode accepted.';

        ------------------------------------------------------------
        -- VH-INT-03
        -- Invalid episode-series association is rejected on INSERT.
        ------------------------------------------------------------

        v_exception_caught := FALSE;

        BEGIN
            INSERT INTO viewing_histories (
                profile_id,
                title_id,
                episode_id,
                duration_watched,
                is_completed
            )
            VALUES (
                       v_profile_id,
                       v_series_1_id,
                       v_episode_2_id,
                       300,
                       FALSE
                   );

        EXCEPTION
            WHEN raise_exception THEN
                v_exception_caught := TRUE;
        END;

        IF v_exception_caught THEN
            RAISE NOTICE
                'VH-INT-03 PASS: Invalid episode-series association rejected on INSERT.';
        ELSE
            RAISE EXCEPTION
                'VH-INT-03 FAIL: Invalid association was accepted on INSERT.';
        END IF;

        ------------------------------------------------------------
        -- VH-INT-04
        -- Invalid episode-series association is rejected on UPDATE.
        ------------------------------------------------------------

        v_exception_caught := FALSE;

        BEGIN
            UPDATE viewing_histories
            SET episode_id = v_episode_2_id
            WHERE viewing_id = v_viewing_id;

        EXCEPTION
            WHEN raise_exception THEN
                v_exception_caught := TRUE;
        END;

        IF v_exception_caught THEN
            RAISE NOTICE
                'VH-INT-04 PASS: Invalid episode-series association rejected on UPDATE.';
        ELSE
            RAISE EXCEPTION
                'VH-INT-04 FAIL: Invalid association was accepted on UPDATE.';
        END IF;

        ------------------------------------------------------------
        -- FINAL RESULT
        ------------------------------------------------------------

        RAISE NOTICE
            'RESULT: All 4 episode-series integrity trigger tests passed.';

    END;
$$;

ROLLBACK;