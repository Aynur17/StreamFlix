BEGIN;

DO $$
    DECLARE
        v_account_id BIGINT;
        v_age_category_id BIGINT;
        v_profile_id BIGINT;
        v_second_profile_id BIGINT;
        v_title_id BIGINT;
        v_second_title_id BIGINT;
        v_watchlist_id BIGINT;
        v_default_record watchlists%ROWTYPE;
    BEGIN
        -- Prepare test data
        SELECT age_category_id
        INTO v_age_category_id
        FROM age_categories
        WHERE category_name = 'AL';

        INSERT INTO accounts (email, password_hash)
        VALUES ('wl_test@example.com', 'test_hash')
        RETURNING account_id INTO v_account_id;

        INSERT INTO profiles (account_id, profile_name, age_category_id)
        VALUES (v_account_id, 'Watchlist Test 1', v_age_category_id)
        RETURNING profile_id INTO v_profile_id;

        INSERT INTO profiles (account_id, profile_name, age_category_id)
        VALUES (v_account_id, 'Watchlist Test 2', v_age_category_id)
        RETURNING profile_id INTO v_second_profile_id;

        INSERT INTO titles (name, title_type, age_category_id)
        VALUES ('WL Test Film 1', 'FILM', v_age_category_id)
        RETURNING title_id INTO v_title_id;

        INSERT INTO titles (name, title_type, age_category_id)
        VALUES ('WL Test Film 2', 'FILM', v_age_category_id)
        RETURNING title_id INTO v_second_title_id;

        -- WL-01: A valid watchlist entry can be inserted.
        INSERT INTO watchlists (profile_id, title_id)
        VALUES (v_profile_id, v_title_id)
        RETURNING watchlist_id INTO v_watchlist_id;

        RAISE NOTICE 'WL-01 PASS: Valid watchlist entry inserted.';

        -- WL-02: The primary key is generated automatically.
        IF v_watchlist_id IS NOT NULL AND v_watchlist_id > 0 THEN
            RAISE NOTICE 'WL-02 PASS: Watchlist ID generated automatically.';
        ELSE
            RAISE EXCEPTION 'WL-02 FAIL: Watchlist ID was not generated.';
        END IF;

        -- WL-03: The default added_at timestamp is applied.
        INSERT INTO watchlists (profile_id, title_id)
        VALUES (v_profile_id, v_second_title_id)
        RETURNING * INTO v_default_record;

        IF v_default_record.added_at IS NOT NULL THEN
            RAISE NOTICE 'WL-03 PASS: Default added_at timestamp applied.';
        ELSE
            RAISE EXCEPTION 'WL-03 FAIL: Default added_at timestamp was not applied.';
        END IF;

        -- WL-04: The same title cannot be added twice to one profile.
        BEGIN
            INSERT INTO watchlists (profile_id, title_id)
            VALUES (v_profile_id, v_title_id);

            RAISE EXCEPTION 'WL-04 FAIL: Duplicate watchlist entry was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'WL-04 PASS: Duplicate entry for the same profile rejected.';
        END;

        -- WL-05: The same title can be added to a different profile.
        INSERT INTO watchlists (profile_id, title_id)
        VALUES (v_second_profile_id, v_title_id);

        RAISE NOTICE 'WL-05 PASS: Same title can be added to a different profile.';

        -- WL-06: An invalid profile_id is rejected.
        BEGIN
            INSERT INTO watchlists (profile_id, title_id)
            VALUES (-1, v_title_id);

            RAISE EXCEPTION 'WL-06 FAIL: Invalid profile_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'WL-06 PASS: Invalid profile_id rejected.';
        END;

        -- WL-07: An invalid title_id is rejected.
        BEGIN
            INSERT INTO watchlists (profile_id, title_id)
            VALUES (v_profile_id, -1);

            RAISE EXCEPTION 'WL-07 FAIL: Invalid title_id was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'WL-07 PASS: Invalid title_id rejected.';
        END;

        -- WL-08: A NULL profile_id is rejected.
        BEGIN
            INSERT INTO watchlists (profile_id, title_id)
            VALUES (NULL, v_title_id);

            RAISE EXCEPTION 'WL-08 FAIL: NULL profile_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'WL-08 PASS: NULL profile_id rejected.';
        END;

        -- WL-09: A NULL title_id is rejected.
        BEGIN
            INSERT INTO watchlists (profile_id, title_id)
            VALUES (v_profile_id, NULL);

            RAISE EXCEPTION 'WL-09 FAIL: NULL title_id was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'WL-09 PASS: NULL title_id rejected.';
        END;

    END $$;

ROLLBACK;