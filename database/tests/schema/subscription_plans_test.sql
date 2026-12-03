BEGIN;

DO $$
    DECLARE
        generated_plan_id BIGINT;
    BEGIN

        -- TEST 1: Insert a valid SD subscription plan.
        INSERT INTO subscription_plans (plan_name, monthly_price)
        VALUES ('SD', 5.99)
        RETURNING plan_id INTO generated_plan_id;

        IF generated_plan_id IS NULL THEN
            RAISE EXCEPTION 'TEST 1 FAILED: Plan ID was not generated.';
        END IF;

        RAISE NOTICE 'TEST 1 PASSED: SD plan inserted and primary key generated.';


        -- TEST 2: Insert a valid HD subscription plan.
        INSERT INTO subscription_plans (plan_name, monthly_price)
        VALUES ('HD', 8.99);

        RAISE NOTICE 'TEST 2 PASSED: HD plan inserted successfully.';


        -- TEST 3: Insert a valid UHD subscription plan.
        INSERT INTO subscription_plans (plan_name, monthly_price)
        VALUES ('UHD', 11.99);

        RAISE NOTICE 'TEST 3 PASSED: UHD plan inserted successfully.';


        -- TEST 4: Reject a duplicate plan name.
        BEGIN
            INSERT INTO subscription_plans (plan_name, monthly_price)
            VALUES ('SD', 7.99);

            RAISE EXCEPTION 'TEST 4 FAILED: Duplicate plan name was accepted.';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'TEST 4 PASSED: Duplicate plan name rejected.';
        END;


        -- TEST 5: Reject a plan name without a matching playback quality.
        BEGIN
            INSERT INTO subscription_plans (plan_name, monthly_price)
            VALUES ('4K', 14.99);

            RAISE EXCEPTION 'TEST 5 FAILED: Invalid plan name was accepted.';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'TEST 5 PASSED: Plan without matching playback quality rejected.';
        END;


        -- TEST 6: Reject a negative monthly price.
        BEGIN
            INSERT INTO subscription_plans (plan_name, monthly_price)
            VALUES ('INVALID', -5.00);

            RAISE EXCEPTION 'TEST 6 FAILED: Negative monthly price was accepted.';
        EXCEPTION
            WHEN check_violation OR foreign_key_violation THEN
                RAISE NOTICE 'TEST 6 PASSED: Negative monthly price rejected.';
        END;


        -- TEST 7: Reject a NULL plan name.
        BEGIN
            INSERT INTO subscription_plans (plan_name, monthly_price)
            VALUES (NULL, 5.99);

            RAISE EXCEPTION 'TEST 7 FAILED: NULL plan name was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 7 PASSED: NULL plan name rejected.';
        END;


        -- TEST 8: Reject a NULL monthly price.
        BEGIN
            INSERT INTO subscription_plans (plan_name, monthly_price)
            VALUES ('SD', NULL);

            RAISE EXCEPTION 'TEST 8 FAILED: NULL monthly price was accepted.';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'TEST 8 PASSED: NULL monthly price rejected.';
        END;

    END $$;

ROLLBACK;