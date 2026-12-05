BEGIN;

DO $$
    DECLARE
        test_account_id BIGINT;
        test_plan_id BIGINT;
        test_subscription_id BIGINT;
        generated_payment_id BIGINT;
        default_discount NUMERIC(10, 2);
    BEGIN

        -- TEST SETUP: Create a temporary account.
        INSERT INTO accounts (email, password_hash)
        VALUES (
                   'payments_test_' || txid_current() || '@example.test',
                   'test_password_hash'
               )
        RETURNING account_id INTO test_account_id;


        -- TEST SETUP: Ensure the required subscription plan exists.
        INSERT INTO subscription_plans (plan_name, monthly_price)
        VALUES ('SD', 5.99)
        ON CONFLICT (plan_name) DO NOTHING;

        SELECT plan_id
        INTO test_plan_id
        FROM subscription_plans
        WHERE plan_name = 'SD';


        -- TEST SETUP: Create a temporary active subscription.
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
                   'ACTIVE'
               )
        RETURNING subscription_id INTO test_subscription_id;


        -- TEST 1: Insert a valid PAID payment.
        INSERT INTO payments (
            subscription_id,
            payment_date,
            amount,
            applied_discount,
            payment_status
        )
        VALUES (
                   test_subscription_id,
                   CURRENT_DATE,
                   5.99,
                   0,
                   'PAID'
               )
        RETURNING payment_id INTO generated_payment_id;

        IF generated_payment_id IS NULL THEN
            RAISE EXCEPTION 'TEST 1 FAILED: Payment ID was not generated.';
        END IF;

        RAISE NOTICE 'TEST 1 PASSED: Valid PAID payment inserted and ID generated.';


        -- TEST 2: Insert a valid OPEN payment.
        INSERT INTO payments (
            subscription_id,
            payment_date,
            amount,
            payment_status
        )
        VALUES (
                   test_subscription_id,
                   CURRENT_DATE,
                   5.99,
                   'OPEN'
               );

        RAISE NOTICE 'TEST 2 PASSED: Valid OPEN payment inserted.';


        -- TEST 3: Insert a valid FAILED payment.
        INSERT INTO payments (
            subscription_id,
            payment_date,
            amount,
            payment_status
        )
        VALUES (
                   test_subscription_id,
                   CURRENT_DATE,
                   5.99,
                   'FAILED'
               );

        RAISE NOTICE 'TEST 3 PASSED: Valid FAILED payment inserted.';


        -- TEST 4: Verify automatic primary-key generation.
        IF generated_payment_id IS NULL OR generated_payment_id <= 0 THEN
            RAISE EXCEPTION 'TEST 4 FAILED: Invalid generated payment ID.';
        END IF;

        RAISE NOTICE 'TEST 4 PASSED: Payment primary key generated automatically.';


        -- TEST 5: Reject a non-existent subscription.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                payment_status
            )
            VALUES (
                       -1,
                       CURRENT_DATE,
                       5.99,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 5 FAILED: Non-existent subscription was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TEST 5 PASSED: Non-existent subscription rejected.';
        END;


        -- TEST 6: Reject a negative payment amount.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                payment_status
            )
            VALUES (
                       test_subscription_id,
                       CURRENT_DATE,
                       -5.99,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 6 FAILED: Negative payment amount was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'TEST 6 PASSED: Negative payment amount rejected.';
        END;


        -- TEST 7: Reject a negative applied discount.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                applied_discount,
                payment_status
            )
            VALUES (
                       test_subscription_id,
                       CURRENT_DATE,
                       5.99,
                       -1.00,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 7 FAILED: Negative applied discount was accepted.';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'TEST 7 PASSED: Negative applied discount rejected.';
        END;


        -- TEST 8: Verify that applied_discount defaults to zero.
        INSERT INTO payments (
            subscription_id,
            payment_date,
            amount,
            payment_status
        )
        VALUES (
                   test_subscription_id,
                   CURRENT_DATE,
                   5.99,
                   'PAID'
               )
        RETURNING applied_discount INTO default_discount;

        IF default_discount <> 0 THEN
            RAISE EXCEPTION 'TEST 8 FAILED: Default applied discount was not zero.';
        END IF;

        RAISE NOTICE 'TEST 8 PASSED: Applied discount defaults to zero.';


        -- TEST 9: Reject a NULL subscription ID.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                payment_status
            )
            VALUES (
                       NULL,
                       CURRENT_DATE,
                       5.99,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 9 FAILED: NULL subscription ID was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 9 PASSED: NULL subscription ID rejected.';
        END;


        -- TEST 10: Reject a NULL payment date.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                payment_status
            )
            VALUES (
                       test_subscription_id,
                       NULL,
                       5.99,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 10 FAILED: NULL payment date was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 10 PASSED: NULL payment date rejected.';
        END;


        -- TEST 11: Reject a NULL payment amount.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                payment_status
            )
            VALUES (
                       test_subscription_id,
                       CURRENT_DATE,
                       NULL,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 11 FAILED: NULL payment amount was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 11 PASSED: NULL payment amount rejected.';
        END;


        -- TEST 12: Reject a NULL applied discount.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                applied_discount,
                payment_status
            )
            VALUES (
                       test_subscription_id,
                       CURRENT_DATE,
                       5.99,
                       NULL,
                       'PAID'
                   );

            RAISE EXCEPTION 'TEST 12 FAILED: NULL applied discount was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 12 PASSED: NULL applied discount rejected.';
        END;


        -- TEST 13: Reject a NULL payment status.
        BEGIN
            INSERT INTO payments (
                subscription_id,
                payment_date,
                amount,
                payment_status
            )
            VALUES (
                       test_subscription_id,
                       CURRENT_DATE,
                       5.99,
                       NULL
                   );

            RAISE EXCEPTION 'TEST 13 FAILED: NULL payment status was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 13 PASSED: NULL payment status rejected.';
        END;

    END $$;

ROLLBACK;