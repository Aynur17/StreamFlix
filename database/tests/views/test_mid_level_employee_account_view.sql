BEGIN;

-- TEST 1: Verify that the view exists
DO $$
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.views
            WHERE table_name = 'mid_level_employee_account_view'
        ) THEN
            RAISE EXCEPTION
                'TEST 1 FAILED: Mid-level Employee Account View does not exist';
        END IF;

        RAISE NOTICE 'TEST 1 PASSED: View exists';
    END $$;


-- TEST 2: Verify the expected columns
DO $$
    DECLARE
        actual_columns TEXT[];
        expected_columns TEXT[] := ARRAY[
            'account_id',
            'email',
            'is_activated',
            'account_status',
            'profile_id',
            'profile_name',
            'profile_image',
            'age_category',
            'minimum_age'
            ];
    BEGIN
        SELECT ARRAY_AGG(column_name ORDER BY ordinal_position)
        INTO actual_columns
        FROM information_schema.columns
        WHERE table_name = 'mid_level_employee_account_view';

        IF actual_columns IS DISTINCT FROM expected_columns THEN
            RAISE EXCEPTION
                'TEST 2 FAILED: Unexpected columns. Actual: %',
                actual_columns;
        END IF;

        RAISE NOTICE 'TEST 2 PASSED: Expected columns are present';
    END $$;


-- TEST 3: Verify that sensitive account fields are excluded
DO $$
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM information_schema.columns
            WHERE table_name = 'mid_level_employee_account_view'
              AND column_name IN (
                                  'password_hash',
                                  'failed_login_attempts',
                                  'blocked_until'
                )
        ) THEN
            RAISE EXCEPTION
                'TEST 3 FAILED: Sensitive account fields are exposed';
        END IF;

        RAISE NOTICE
            'TEST 3 PASSED: Sensitive account fields are excluded';
    END $$;


-- TEST 4: Verify that view data matches the underlying tables
DO $$
    BEGIN
        IF EXISTS (
            (
                SELECT
                    a.account_id,
                    a.email,
                    a.is_activated,
                    a.account_status,
                    p.profile_id,
                    p.profile_name,
                    p.profile_image,
                    ac.category_name AS age_category,
                    ac.minimum_age
                FROM accounts a
                         LEFT JOIN profiles p
                                   ON a.account_id = p.account_id
                         LEFT JOIN age_categories ac
                                   ON p.age_category_id = ac.age_category_id

                EXCEPT

                SELECT
                    account_id,
                    email,
                    is_activated,
                    account_status,
                    profile_id,
                    profile_name,
                    profile_image,
                    age_category,
                    minimum_age
                FROM mid_level_employee_account_view
            )

            UNION ALL

            (
                SELECT
                    account_id,
                    email,
                    is_activated,
                    account_status,
                    profile_id,
                    profile_name,
                    profile_image,
                    age_category,
                    minimum_age
                FROM mid_level_employee_account_view

                EXCEPT

                SELECT
                    a.account_id,
                    a.email,
                    a.is_activated,
                    a.account_status,
                    p.profile_id,
                    p.profile_name,
                    p.profile_image,
                    ac.category_name AS age_category,
                    ac.minimum_age
                FROM accounts a
                         LEFT JOIN profiles p
                                   ON a.account_id = p.account_id
                         LEFT JOIN age_categories ac
                                   ON p.age_category_id = ac.age_category_id
            )
        ) THEN
            RAISE EXCEPTION
                'TEST 4 FAILED: View data does not match underlying tables';
        END IF;

        RAISE NOTICE
            'TEST 4 PASSED: View data matches underlying tables';
    END $$;


-- TEST 5: Verify that every account is represented
DO $$
    BEGIN
        IF (
               SELECT COUNT(*)
               FROM accounts
           ) > (
               SELECT COUNT(DISTINCT account_id)
               FROM mid_level_employee_account_view
           ) THEN
            RAISE EXCEPTION
                'TEST 5 FAILED: Not every account is represented';
        END IF;

        RAISE NOTICE
            'TEST 5 PASSED: Every account is represented';
    END $$;

-- End test
ROLLBACK;