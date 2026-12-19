BEGIN;

-- TEST 1: Verify that the view exists
DO $$
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.views
            WHERE table_name =
                  'mid_level_employee_profile_preferences_view'
        ) THEN
            RAISE EXCEPTION
                'TEST 1 FAILED: Profile Preferences View does not exist';
        END IF;

        RAISE NOTICE 'TEST 1 PASSED: View exists';
    END $$;


-- TEST 2: Verify the expected columns
DO $$
    DECLARE
        actual_columns TEXT[];
        expected_columns TEXT[] := ARRAY[
            'preference_id',
            'profile_id',
            'profile_name',
            'preferred_content_type',
            'minimum_age_category_id'
            ];
    BEGIN
        SELECT ARRAY_AGG(column_name ORDER BY ordinal_position)
        INTO actual_columns
        FROM information_schema.columns
        WHERE table_name =
              'mid_level_employee_profile_preferences_view';

        IF actual_columns IS DISTINCT FROM expected_columns THEN
            RAISE EXCEPTION
                'TEST 2 FAILED: Unexpected columns. Actual: %',
                actual_columns;
        END IF;

        RAISE NOTICE 'TEST 2 PASSED: Expected columns are present';
    END $$;


-- TEST 3: Verify that sensitive fields are excluded
DO $$
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM information_schema.columns
            WHERE table_name =
                  'mid_level_employee_profile_preferences_view'
              AND column_name IN (
                                  'password_hash',
                                  'failed_login_attempts',
                                  'blocked_until',
                                  'email',
                                  'payment_id',
                                  'subscription_id'
                )
        ) THEN
            RAISE EXCEPTION
                'TEST 3 FAILED: Sensitive fields are exposed';
        END IF;

        RAISE NOTICE
            'TEST 3 PASSED: Sensitive fields are excluded';
    END $$;


-- TEST 4: Verify that view data matches the underlying tables
DO $$
    BEGIN
        IF EXISTS (
            (
                SELECT
                    pp.preference_id,
                    pp.profile_id,
                    p.profile_name,
                    pp.preferred_content_type,
                    pp.minimum_age_category_id
                FROM profile_preferences pp
                         LEFT JOIN profiles p
                                   ON pp.profile_id = p.profile_id

                EXCEPT

                SELECT
                    preference_id,
                    profile_id,
                    profile_name,
                    preferred_content_type,
                    minimum_age_category_id
                FROM mid_level_employee_profile_preferences_view
            )

            UNION ALL

            (
                SELECT
                    preference_id,
                    profile_id,
                    profile_name,
                    preferred_content_type,
                    minimum_age_category_id
                FROM mid_level_employee_profile_preferences_view

                EXCEPT

                SELECT
                    pp.preference_id,
                    pp.profile_id,
                    p.profile_name,
                    pp.preferred_content_type,
                    pp.minimum_age_category_id
                FROM profile_preferences pp
                         LEFT JOIN profiles p
                                   ON pp.profile_id = p.profile_id
            )
        ) THEN
            RAISE EXCEPTION
                'TEST 4 FAILED: View data does not match underlying tables';
        END IF;

        RAISE NOTICE
            'TEST 4 PASSED: View data matches underlying tables';
    END $$;


-- TEST 5: Verify that every preference record is represented
DO $$
    BEGIN
        IF (
               SELECT COUNT(*)
               FROM profile_preferences
           ) > (
               SELECT COUNT(DISTINCT preference_id)
               FROM mid_level_employee_profile_preferences_view
           ) THEN
            RAISE EXCEPTION
                'TEST 5 FAILED: Not every preference record is represented';
        END IF;

        RAISE NOTICE
            'TEST 5 PASSED: Every preference record is represented';
    END $$;


ROLLBACK;