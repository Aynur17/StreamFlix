BEGIN;

DO $$
    DECLARE
        test_account_id BIGINT;
        test_plan_id BIGINT;
        generated_subscription_id BIGINT;
    BEGIN

        -- TEST SETUP: Create a temporary account for testing.
        INSERT INTO accounts (email, password_hash)
        VALUES (
                   'subscription_test_' || txid_current() || '@example.test',
                   'test_password_hash'
               )
        RETURNING account_id INTO test_account_id;

        -- TEST SETUP: Ensure the required subscription plans exist.
        -- Existing plans are retained if they are already present.
        INSERT INTO subscription_plans (plan_name, monthly_price)
        VALUES
            ('SD', 5.99),
            ('HD', 8.99),
            ('UHD', 11.99)
        ON CONFLICT (plan_name) DO NOTHING;

        SELECT plan_id
        INTO test_plan_id
        FROM subscription_plans
        WHERE plan_name = 'SD';


        -- TEST 1: Insert a valid TRIAL subscription.
        INSERT INTO account_subscriptions (
            account_id,
            plan_id,
            start_date,
            end_date,
            subscription_status
        )
        VALUES (
                   test_account_id,
                   test_plan_id,
                   CURRENT_DATE,
                   NULL,
                   'TRIAL'
               )
        RETURNING subscription_id INTO generated_subscription_id;

        IF generated_subscription_id IS NULL THEN
            RAISE EXCEPTION 'TEST 1 FAILED: Subscription ID was not generated.';
        END IF;

        RAISE NOTICE 'TEST 1 PASSED: Valid TRIAL subscription inserted and ID generated.';


        -- TEST 2: Insert a valid ACTIVE subscription.
        INSERT INTO account_subscriptions (
            account_id,
            plan_id,
            start_date,
            end_date,
            subscription_status
        )
        VALUES (
                   test_account_id,
                   test_plan_id,
                   CURRENT_DATE - 30,
                   NULL,
                   'ACTIVE'
               );

        RAISE NOTICE 'TEST 2 PASSED: Valid ACTIVE subscription inserted.';


        -- TEST 3: Insert a valid CANCELLED subscription.
        INSERT INTO account_subscriptions (
            account_id,
            plan_id,
            start_date,
            end_date,
            subscription_status
        )
        VALUES (
                   test_account_id,
                   test_plan_id,
                   CURRENT_DATE - 30,
                   CURRENT_DATE - 1,
                   'CANCELLED'
               );

        RAISE NOTICE 'TEST 3 PASSED: Valid CANCELLED subscription inserted.';


        -- TEST 4: Verify that the primary key is generated automatically.
        IF generated_subscription_id IS NULL OR generated_subscription_id <= 0 THEN
            RAISE EXCEPTION 'TEST 4 FAILED: Invalid generated subscription ID.';
        END IF;

        RAISE NOTICE 'TEST 4 PASSED: Subscription primary key generated automatically.';


        -- TEST 5: Reject a non-existent account.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       -1,
                       test_plan_id,
                       CURRENT_DATE,
                       'ACTIVE'
                   );

            RAISE EXCEPTION 'TEST 5 FAILED: Non-existent account was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TEST 5 PASSED: Non-existent account rejected.';
        END;


        -- TEST 6: Reject a non-existent subscription plan.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       test_account_id,
                       -1,
                       CURRENT_DATE,
                       'ACTIVE'
                   );

            RAISE EXCEPTION 'TEST 6 FAILED: Non-existent subscription plan was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TEST 6 PASSED: Non-existent subscription plan rejected.';
        END;


        -- TEST 7: Reject an invalid subscription status.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       test_account_id,
                       test_plan_id,
                       CURRENT_DATE,
                       'SUSPENDED'
                   );

            RAISE EXCEPTION 'TEST 7 FAILED: Invalid subscription status was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'TEST 7 PASSED: Invalid subscription status rejected.';
        END;


        -- TEST 8: Reject an end date earlier than the start date.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                end_date,
                subscription_status
            )
            VALUES (
                       test_account_id,
                       test_plan_id,
                       CURRENT_DATE,
                       CURRENT_DATE - 1,
                       'CANCELLED'
                   );

            RAISE EXCEPTION 'TEST 8 FAILED: End date earlier than start date was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'TEST 8 PASSED: End date earlier than start date rejected.';
        END;


        -- TEST 9: Allow a NULL end date for an ongoing subscription.
        INSERT INTO account_subscriptions (
            account_id,
            plan_id,
            start_date,
            end_date,
            subscription_status
        )
        VALUES (
                   test_account_id,
                   test_plan_id,
                   CURRENT_DATE,
                   NULL,
                   'ACTIVE'
               );

        RAISE NOTICE 'TEST 9 PASSED: NULL end date accepted for ongoing subscription.';


        -- TEST 10: Reject a NULL account ID.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       NULL,
                       test_plan_id,
                       CURRENT_DATE,
                       'ACTIVE'
                   );

            RAISE EXCEPTION 'TEST 10 FAILED: NULL account ID was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 10 PASSED: NULL account ID rejected.';
        END;


        -- TEST 11: Reject a NULL plan ID.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       test_account_id,
                       NULL,
                       CURRENT_DATE,
                       'ACTIVE'
                   );

            RAISE EXCEPTION 'TEST 11 FAILED: NULL plan ID was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 11 PASSED: NULL plan ID rejected.';
        END;


        -- TEST 12: Reject a NULL start date.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       test_account_id,
                       test_plan_id,
                       NULL,
                       'ACTIVE'
                   );

            RAISE EXCEPTION 'TEST 12 FAILED: NULL start date was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 12 PASSED: NULL start date rejected.';
        END;


        -- TEST 13: Reject a NULL subscription status.
        BEGIN
            INSERT INTO account_subscriptions (
                account_id,
                plan_id,
                start_date,
                subscription_status
            )
            VALUES (
                       test_account_id,
                       test_plan_id,
                       CURRENT_DATE,
                       NULL
                   );

            RAISE EXCEPTION 'TEST 13 FAILED: NULL subscription status was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 13 PASSED: NULL subscription status rejected.';
        END;

    END $$;

ROLLBACK;