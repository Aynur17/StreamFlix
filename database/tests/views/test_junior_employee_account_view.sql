BEGIN;

-- ============================================================
-- TEST 1: Verify that the view exists
-- ============================================================
DO $$
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.views
            WHERE table_schema = 'public'
              AND table_name = 'junior_employee_account_view'
        ) THEN
            RAISE EXCEPTION
                'TEST 1 FAILED: Junior Employee view does not exist.';
        END IF;

        RAISE NOTICE
            'TEST 1 PASSED: Junior Employee view exists.';
    END;
$$;

-- ============================================================
-- TEST 2: Verify that the view contains the expected columns
-- ============================================================
DO $$
    DECLARE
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

        actual_columns TEXT[];
    BEGIN
        SELECT ARRAY_AGG(column_name ORDER BY ordinal_position)
        INTO actual_columns
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'junior_employee_account_view';

        IF actual_columns IS DISTINCT FROM expected_columns THEN
            RAISE EXCEPTION
                'TEST 2 FAILED: Expected columns %, but found %.',
                expected_columns,
                actual_columns;
        END IF;

        RAISE NOTICE
            'TEST 2 PASSED: All expected columns are present and ordered correctly.';
    END;
$$;

-- ============================================================
-- TEST 3: Verify that sensitive information is not exposed
-- ============================================================
DO $$
    DECLARE
        sensitive_columns TEXT[] := ARRAY[
            'password_hash',
            'failed_login_attempts',
            'blocked_until',
            'subscription_id',
            'payment_id',
            'payment_method',
            'viewing_history'
            ];

        exposed_columns TEXT[];
    BEGIN
        SELECT ARRAY_AGG(column_name)
        INTO exposed_columns
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'junior_employee_account_view'
          AND column_name = ANY(sensitive_columns);

        IF exposed_columns IS NOT NULL THEN
            RAISE EXCEPTION
                'TEST 3 FAILED: Sensitive columns are exposed: %.',
                exposed_columns;
        END IF;

        RAISE NOTICE
            'TEST 3 PASSED: No listed sensitive columns are exposed.';
    END;
$$;

-- ============================================================
-- TEST 4: Verify that view data matches the underlying tables
-- ============================================================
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
                FROM junior_employee_account_view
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
                FROM junior_employee_account_view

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
                'TEST 4 FAILED: View data does not match the underlying tables.';
        END IF;

        RAISE NOTICE
            'TEST 4 PASSED: View data matches the underlying tables.';
    END;
$$;

-- ============================================================
-- TEST 5: Verify that accounts without profiles are included
-- ============================================================
DO $$
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM accounts a
            WHERE NOT EXISTS (
                SELECT 1
                FROM junior_employee_account_view v
                WHERE v.account_id = a.account_id
            )
        ) THEN
            RAISE EXCEPTION
                'TEST 5 FAILED: Some accounts are missing from the view.';
        END IF;

        RAISE NOTICE
            'TEST 5 PASSED: All accounts are represented in the view.';
    END;
$$;

-- ============================================================
-- TEST 6: Display the view contents for manual inspection
-- ============================================================
SELECT *
FROM junior_employee_account_view
ORDER BY account_id, profile_id;

-- End test
ROLLBACK;