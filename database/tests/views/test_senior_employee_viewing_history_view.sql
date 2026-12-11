BEGIN;

-- TEST 1: Verify that the view exists
DO $$
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.views
            WHERE table_name = 'senior_employee_viewing_history_view'
        ) THEN
            RAISE EXCEPTION 'TEST 1 FAILED: View does not exist.';
        END IF;

        RAISE NOTICE 'TEST 1 PASSED: View exists.';
    END $$;


-- TEST 2: Verify the exact column names and order
DO $$
    DECLARE
        actual_columns TEXT[];
        expected_columns TEXT[] := ARRAY[
            'account_id',
            'email',
            'account_status',
            'profile_id',
            'profile_name',
            'viewing_id',
            'title_id',
            'title_name',
            'title_type',
            'episode_id',
            'episode_number',
            'episode_name',
            'started_at',
            'duration_watched',
            'is_completed',
            'last_position',
            'auto_continued'
            ];
    BEGIN
        SELECT ARRAY_AGG(column_name ORDER BY ordinal_position)
        INTO actual_columns
        FROM information_schema.columns
        WHERE table_name = 'senior_employee_viewing_history_view';

        IF actual_columns IS DISTINCT FROM expected_columns THEN
            RAISE EXCEPTION
                'TEST 2 FAILED: Expected %, got %',
                expected_columns, actual_columns;
        END IF;

        RAISE NOTICE 'TEST 2 PASSED: Column names and order are correct.';
    END $$;


-- TEST 3: Verify that sensitive account fields are not exposed
DO $$
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM information_schema.columns
            WHERE table_name = 'senior_employee_viewing_history_view'
              AND column_name IN (
                                  'password_hash',
                                  'failed_login_attempts',
                                  'blocked_until'
                )
        ) THEN
            RAISE EXCEPTION
                'TEST 3 FAILED: Sensitive account fields are exposed.';
        END IF;

        RAISE NOTICE
            'TEST 3 PASSED: Sensitive account fields are not exposed.';
    END $$;


-- TEST 4: Verify that the view matches the source tables
DO $$
    BEGIN
        IF EXISTS (
            (
                SELECT
                    a.account_id,
                    a.email,
                    a.account_status,
                    p.profile_id,
                    p.profile_name,
                    vh.viewing_id,
                    t.title_id,
                    t.name AS title_name,
                    t.title_type,
                    e.episode_id,
                    e.episode_number,
                    e.name AS episode_name,
                    vh.started_at,
                    vh.duration_watched,
                    vh.is_completed,
                    vh.last_position,
                    vh.auto_continued
                FROM viewing_histories vh
                         JOIN profiles p ON vh.profile_id = p.profile_id
                         JOIN accounts a ON p.account_id = a.account_id
                         JOIN titles t ON vh.title_id = t.title_id
                         LEFT JOIN episodes e ON vh.episode_id = e.episode_id

                EXCEPT

                SELECT
                    account_id,
                    email,
                    account_status,
                    profile_id,
                    profile_name,
                    viewing_id,
                    title_id,
                    title_name,
                    title_type,
                    episode_id,
                    episode_number,
                    episode_name,
                    started_at,
                    duration_watched,
                    is_completed,
                    last_position,
                    auto_continued
                FROM senior_employee_viewing_history_view
            )

            UNION ALL

            (
                SELECT
                    account_id,
                    email,
                    account_status,
                    profile_id,
                    profile_name,
                    viewing_id,
                    title_id,
                    title_name,
                    title_type,
                    episode_id,
                    episode_number,
                    episode_name,
                    started_at,
                    duration_watched,
                    is_completed,
                    last_position,
                    auto_continued
                FROM senior_employee_viewing_history_view

                EXCEPT

                SELECT
                    a.account_id,
                    a.email,
                    a.account_status,
                    p.profile_id,
                    p.profile_name,
                    vh.viewing_id,
                    t.title_id,
                    t.name AS title_name,
                    t.title_type,
                    e.episode_id,
                    e.episode_number,
                    e.name AS episode_name,
                    vh.started_at,
                    vh.duration_watched,
                    vh.is_completed,
                    vh.last_position,
                    vh.auto_continued
                FROM viewing_histories vh
                         JOIN profiles p ON vh.profile_id = p.profile_id
                         JOIN accounts a ON p.account_id = a.account_id
                         JOIN titles t ON vh.title_id = t.title_id
                         LEFT JOIN episodes e ON vh.episode_id = e.episode_id
            )
        ) THEN
            RAISE EXCEPTION
                'TEST 4 FAILED: View data does not match the source tables.';
        END IF;

        RAISE NOTICE
            'TEST 4 PASSED: View data matches the source tables.';
    END $$;


-- TEST 5: Verify that every viewing history record is represented
DO $$
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM viewing_histories vh
                     LEFT JOIN senior_employee_viewing_history_view v
                               ON vh.viewing_id = v.viewing_id
            WHERE v.viewing_id IS NULL
        ) THEN
            RAISE EXCEPTION
                'TEST 5 FAILED: Some viewing history records are missing.';
        END IF;

        RAISE NOTICE
            'TEST 5 PASSED: Every viewing history record is represented.';
    END $$;


ROLLBACK;