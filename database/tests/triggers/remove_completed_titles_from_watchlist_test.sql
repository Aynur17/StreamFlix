/*Purpose:
    Verify that completed films and fully completed series are
    automatically removed from a profile's watchlist.

    All test data is rolled back at the end.*/
BEGIN;

DO $$
    DECLARE
        v_account_id BIGINT;
        v_age_category_id BIGINT;
        v_profile_id BIGINT;

        v_incomplete_film_id BIGINT;
        v_completed_film_id BIGINT;
        v_series_id BIGINT;

        v_season_id BIGINT;
        v_episode_1_id BIGINT;
        v_episode_2_id BIGINT;

        v_viewing_id BIGINT;
    BEGIN

        ------------------------------------------------------------
        -- PREPARE TEST DATA
        ------------------------------------------------------------

        -- Retrieve the existing AL age category.
        SELECT age_category_id
        INTO v_age_category_id
        FROM age_categories
        WHERE category_name = 'AL';

        IF v_age_category_id IS NULL THEN
            RAISE EXCEPTION
                'TEST SETUP FAIL: Age category AL was not found.';
        END IF;

        -- Create a temporary test account.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'trigger_test_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_account_id;

        -- Create a test profile.
        INSERT INTO profiles (
            account_id,
            profile_name,
            age_category_id
        )
        VALUES (
                   v_account_id,
                   'Watchlist Trigger Test',
                   v_age_category_id
               )
        RETURNING profile_id INTO v_profile_id;

        -- Create a film used to test UPDATE completion.
        INSERT INTO titles (
            name,
            title_type,
            age_category_id
        )
        VALUES (
                   'Trigger Test Film Update',
                   'FILM',
                   v_age_category_id
               )
        RETURNING title_id INTO v_incomplete_film_id;

        -- Create a film used to test INSERT completion.
        INSERT INTO titles (
            name,
            title_type,
            age_category_id
        )
        VALUES (
                   'Trigger Test Film Insert',
                   'FILM',
                   v_age_category_id
               )
        RETURNING title_id INTO v_completed_film_id;

        -- Create a test series.
        INSERT INTO titles (
            name,
            title_type,
            age_category_id
        )
        VALUES (
                   'Trigger Test Series',
                   'SERIES',
                   v_age_category_id
               )
        RETURNING title_id INTO v_series_id;

        INSERT INTO series (
            title_id
        )
        VALUES (
                   v_series_id
               );

        -- Create one season for the test series.
        INSERT INTO seasons (
            series_id,
            season_number
        )
        VALUES (
                   v_series_id,
                   1
               )
        RETURNING season_id INTO v_season_id;

        -- Create two episodes in the season.
        INSERT INTO episodes (
            season_id,
            episode_number,
            name,
            duration_in_seconds
        )
        VALUES (
                   v_season_id,
                   1,
                   'Trigger Test Episode 1',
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
                   v_season_id,
                   2,
                   'Trigger Test Episode 2',
                   1800
               )
        RETURNING episode_id INTO v_episode_2_id;

        ------------------------------------------------------------
        -- TRG-WL-01
        -- Incomplete film remains on the watchlist.
        ------------------------------------------------------------

        INSERT INTO watchlists (
            profile_id,
            title_id
        )
        VALUES (
                   v_profile_id,
                   v_incomplete_film_id
               );

        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            duration_watched,
            is_completed
        )
        VALUES (
                   v_profile_id,
                   v_incomplete_film_id,
                   300,
                   FALSE
               )
        RETURNING viewing_id INTO v_viewing_id;

        IF EXISTS (
            SELECT 1
            FROM watchlists
            WHERE profile_id = v_profile_id
              AND title_id = v_incomplete_film_id
        )
        THEN
            RAISE NOTICE
                'TRG-WL-01 PASS: Incomplete film remains on the watchlist.';
        ELSE
            RAISE EXCEPTION
                'TRG-WL-01 FAIL: Incomplete film was removed from the watchlist.';
        END IF;

        ------------------------------------------------------------
        -- TRG-WL-02
        -- Film is removed after viewing history UPDATE to completed.
        ------------------------------------------------------------

        UPDATE viewing_histories
        SET is_completed = TRUE
        WHERE viewing_id = v_viewing_id;

        IF NOT EXISTS (
            SELECT 1
            FROM watchlists
            WHERE profile_id = v_profile_id
              AND title_id = v_incomplete_film_id
        )
        THEN
            RAISE NOTICE
                'TRG-WL-02 PASS: Film was removed after completion UPDATE.';
        ELSE
            RAISE EXCEPTION
                'TRG-WL-02 FAIL: Completed film remains on the watchlist after UPDATE.';
        END IF;

        ------------------------------------------------------------
        -- TRG-WL-03
        -- Film is removed when completed viewing history is INSERTED.
        ------------------------------------------------------------

        INSERT INTO watchlists (
            profile_id,
            title_id
        )
        VALUES (
                   v_profile_id,
                   v_completed_film_id
               );

        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            duration_watched,
            is_completed
        )
        VALUES (
                   v_profile_id,
                   v_completed_film_id,
                   7200,
                   TRUE
               );

        IF NOT EXISTS (
            SELECT 1
            FROM watchlists
            WHERE profile_id = v_profile_id
              AND title_id = v_completed_film_id
        )
        THEN
            RAISE NOTICE
                'TRG-WL-03 PASS: Film was removed after completed viewing history INSERT.';
        ELSE
            RAISE EXCEPTION
                'TRG-WL-03 FAIL: Completed film remains on the watchlist after INSERT.';
        END IF;

        ------------------------------------------------------------
        -- TRG-WL-04
        -- Series remains on watchlist when only one episode is complete.
        ------------------------------------------------------------

        INSERT INTO watchlists (
            profile_id,
            title_id
        )
        VALUES (
                   v_profile_id,
                   v_series_id
               );

        INSERT INTO viewing_histories (
            profile_id,
            title_id,
            episode_id,
            duration_watched,
            is_completed
        )
        VALUES (
                   v_profile_id,
                   v_series_id,
                   v_episode_1_id,
                   1800,
                   TRUE
               );

        IF EXISTS (
            SELECT 1
            FROM watchlists
            WHERE profile_id = v_profile_id
              AND title_id = v_series_id
        )
        THEN
            RAISE NOTICE
                'TRG-WL-04 PASS: Series remains on watchlist while an episode is incomplete.';
        ELSE
            RAISE EXCEPTION
                'TRG-WL-04 FAIL: Series was removed before all episodes were completed.';
        END IF;

        ------------------------------------------------------------
        -- TRG-WL-05
        -- Series is removed after all episodes are completed.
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
                   v_series_id,
                   v_episode_2_id,
                   1800,
                   TRUE
               );

        IF NOT EXISTS (
            SELECT 1
            FROM watchlists
            WHERE profile_id = v_profile_id
              AND title_id = v_series_id
        )
        THEN
            RAISE NOTICE
                'TRG-WL-05 PASS: Series was removed after all episodes were completed.';
        ELSE
            RAISE EXCEPTION
                'TRG-WL-05 FAIL: Fully completed series remains on the watchlist.';
        END IF;

        ------------------------------------------------------------
        -- FINAL RESULT
        ------------------------------------------------------------

        RAISE NOTICE
            'RESULT: All 5 watchlist trigger tests passed.';

    END;
$$;

ROLLBACK;