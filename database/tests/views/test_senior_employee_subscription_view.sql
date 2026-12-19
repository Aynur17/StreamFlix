BEGIN;

-- ============================================================
-- TEST 1: Verify that the view exists
-- ============================================================

DO $$
    BEGIN
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.views
            WHERE table_name = 'senior_employee_subscription_view'
        ) THEN
            RAISE EXCEPTION
                'Test 1 Failed: senior_employee_subscription_view does not exist.';
        END IF;

        RAISE NOTICE 'Test 1 Passed: View exists.';
    END $$;


-- ============================================================
-- TEST 2: Verify that the view contains the expected columns
-- ============================================================

DO $$
    DECLARE
        actual_columns TEXT[];
        expected_columns TEXT[] := ARRAY[
            'account_id',
            'email',
            'account_status',
            'subscription_id',
            'plan_id',
            'plan_name',
            'monthly_price',
            'start_date',
            'end_date',
            'subscription_status'
            ];
    BEGIN
        SELECT ARRAY_AGG(column_name ORDER BY ordinal_position)
        INTO actual_columns
        FROM information_schema.columns
        WHERE table_name = 'senior_employee_subscription_view';

        IF actual_columns IS DISTINCT FROM expected_columns THEN
            RAISE EXCEPTION
                'Test 2 Failed: Expected columns %, but found %.',
                expected_columns,
                actual_columns;
        END IF;

        RAISE NOTICE 'Test 2 Passed: Expected columns are present.';
    END $$;


-- ============================================================
-- TEST 3: Verify that sensitive information is not exposed
-- ============================================================

DO $$
    DECLARE
        exposed_columns TEXT[];
    BEGIN
        SELECT ARRAY_AGG(column_name)
        INTO exposed_columns
        FROM information_schema.columns
        WHERE table_name = 'senior_employee_subscription_view'
          AND column_name IN (
                              'password_hash',
                              'failed_login_attempts',
                              'blocked_until',
                              'payment_id',
                              'applied_discount',
                              'payment_status'
            );

        IF exposed_columns IS NOT NULL THEN
            RAISE EXCEPTION
                'Test 3 Failed: Sensitive columns are exposed: %.',
                exposed_columns;
        END IF;

        RAISE NOTICE
            'Test 3 Passed: Sensitive columns are not exposed.';
    END $$;


-- ============================================================
-- TEST 4: Verify that view data matches the underlying tables
-- ============================================================

DO $$
    BEGIN
        -- Check for subscription records missing from the view
        IF EXISTS (
            SELECT
                a.account_id,
                a.email,
                a.account_status,
                s.subscription_id,
                s.plan_id,
                sp.plan_name,
                sp.monthly_price,
                s.start_date,
                s.end_date,
                s.subscription_status
            FROM account_subscriptions s
                     JOIN accounts a
                          ON s.account_id = a.account_id
                     JOIN subscription_plans sp
                          ON s.plan_id = sp.plan_id

            EXCEPT

            SELECT
                account_id,
                email,
                account_status,
                subscription_id,
                plan_id,
                plan_name,
                monthly_price,
                start_date,
                end_date,
                subscription_status
            FROM senior_employee_subscription_view
        ) THEN
            RAISE EXCEPTION
                'Test 4 Failed: Records from the underlying tables are missing from the view.';
        END IF;

        -- Check for unexpected records in the view
        IF EXISTS (
            SELECT
                account_id,
                email,
                account_status,
                subscription_id,
                plan_id,
                plan_name,
                monthly_price,
                start_date,
                end_date,
                subscription_status
            FROM senior_employee_subscription_view

            EXCEPT

            SELECT
                a.account_id,
                a.email,
                a.account_status,
                s.subscription_id,
                s.plan_id,
                sp.plan_name,
                sp.monthly_price,
                s.start_date,
                s.end_date,
                s.subscription_status
            FROM account_subscriptions s
                     JOIN accounts a
                          ON s.account_id = a.account_id
                     JOIN subscription_plans sp
                          ON s.plan_id = sp.plan_id
        ) THEN
            RAISE EXCEPTION
                'Test 4 Failed: The view contains unexpected records.';
        END IF;

        RAISE NOTICE
            'Test 4 Passed: View data matches the underlying tables.';
    END $$;


-- ============================================================
-- TEST 5: Verify that every subscription is represented
-- ============================================================

DO $$
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM account_subscriptions s
                     LEFT JOIN senior_employee_subscription_view v
                               ON s.subscription_id = v.subscription_id
            WHERE v.subscription_id IS NULL
        ) THEN
            RAISE EXCEPTION
                'Test 5 Failed: Some subscriptions are missing from the view.';
        END IF;

        RAISE NOTICE
            'Test 5 Passed: Every subscription is represented in the view.';
    END $$;

ROLLBACK;