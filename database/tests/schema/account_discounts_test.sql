BEGIN;

DO $$
    DECLARE
        test_accounts BIGINT[] := ARRAY[]::BIGINT[];
        i INTEGER;
        inviter BIGINT;
        invitee BIGINT;
        inv_id BIGINT;
        discount BIGINT;
        ts TIMESTAMPTZ := CURRENT_TIMESTAMP;
    BEGIN
        -- Create 16 unique test accounts to avoid unintended unique constraint conflicts.
        FOR i IN 1..16 LOOP
                INSERT INTO accounts (email, password_hash)
                VALUES (
                           'adis_test_' || i || '_' || txid_current() || '@example.test',
                           'test_hash'
                       )
                RETURNING account_id INTO inviter;

                test_accounts := array_append(test_accounts, inviter);
            END LOOP;

        -- Create a valid accepted invitation used by the discount tests.
        INSERT INTO invitations (
            inviter_account_id,
            invitee_account_id,
            invitation_token_hash,
            invitation_status,
            created_at,
            expires_at,
            accepted_at
        )
        VALUES (
                   test_accounts[1],
                   test_accounts[2],
                   repeat('a', 64),
                   'ACCEPTED',
                   ts,
                   ts + INTERVAL '7 days',
                   ts + INTERVAL '1 day'
               )
        RETURNING invitation_id INTO inv_id;


        -- ADIS-01: Valid insert, generated ID, default PENDING status
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value
        )
        VALUES (
                   test_accounts[1],
                   inv_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10
               )
        RETURNING discount_id INTO discount;

        IF discount IS NULL
            OR discount <= 0
            OR (
                   SELECT discount_status
                   FROM account_discounts
                   WHERE discount_id = discount
               ) <> 'PENDING'
        THEN
            RAISE EXCEPTION 'ADIS-01 FAILED';
        END IF;

        RAISE NOTICE 'ADIS-01 PASSED: valid insert, ID generation, default status.';


        -- ADIS-02: Valid ACTIVE status
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value,
            discount_status
        )
        VALUES (
                   test_accounts[2],
                   inv_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   15.5,
                   'ACTIVE'
               );

        RAISE NOTICE 'ADIS-02 PASSED: ACTIVE discount accepted.';


        -- ADIS-03: invitation_id is intentionally non-unique
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value
        )
        VALUES (
                   test_accounts[3],
                   inv_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10
               );

        RAISE NOTICE 'ADIS-03 PASSED: repeated invitation reference accepted.';


        -- ADIS-04: account_id must be unique
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[1],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       5
                   );

            RAISE EXCEPTION 'ADIS-04 FAILED';

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'ADIS-04 PASSED: duplicate account discount rejected.';
        END;


        -- ADIS-05: Unsupported status rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value,
                discount_status
            )
            VALUES (
                       test_accounts[4],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       10,
                       'INVALID'
                   );

            RAISE EXCEPTION 'ADIS-05 FAILED';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'ADIS-05 PASSED: invalid status rejected.';
        END;


        -- ADIS-06: Zero percentage rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[5],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       0
                   );

            RAISE EXCEPTION 'ADIS-06 FAILED';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'ADIS-06 PASSED: zero percentage rejected.';
        END;


        -- ADIS-07: Negative percentage rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[6],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       -1
                   );

            RAISE EXCEPTION 'ADIS-07 FAILED';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'ADIS-07 PASSED: negative percentage rejected.';
        END;


        -- ADIS-08: Percentage above 100 rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[7],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       100.01
                   );

            RAISE EXCEPTION 'ADIS-08 FAILED';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'ADIS-08 PASSED: above 100 percentage rejected.';
        END;


        -- ADIS-09: Upper percentage boundary of 100 is allowed
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value
        )
        VALUES (
                   test_accounts[8],
                   inv_id,
                   CURRENT_DATE,
                   CURRENT_DATE,
                   100
               );

        RAISE NOTICE 'ADIS-09 PASSED: 100 percent accepted.';


        -- ADIS-10: End date cannot precede start date
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[9],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE - 1,
                       10
                   );

            RAISE EXCEPTION 'ADIS-10 FAILED';

        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'ADIS-10 PASSED: reversed date range rejected.';
        END;


        -- ADIS-11: Same-day date range is allowed
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value
        )
        VALUES (
                   test_accounts[10],
                   inv_id,
                   CURRENT_DATE,
                   CURRENT_DATE,
                   10
               );

        RAISE NOTICE 'ADIS-11 PASSED: same-day date range accepted.';


        -- ADIS-12: Invalid account foreign key rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       -987654321,
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       10
                   );

            RAISE EXCEPTION 'ADIS-12 FAILED';

        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'ADIS-12 PASSED: invalid account FK rejected.';
        END;


        -- ADIS-13: Invalid invitation foreign key rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[11],
                       -987654321,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       10
                   );

            RAISE EXCEPTION 'ADIS-13 FAILED';

        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'ADIS-13 PASSED: invalid invitation FK rejected.';
        END;


        -- ADIS-14: NULL account_id rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       NULL,
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       10
                   );

            RAISE EXCEPTION 'ADIS-14 FAILED';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'ADIS-14 PASSED: NULL account rejected.';
        END;


        -- ADIS-15: NULL invitation_id rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[12],
                       NULL,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       10
                   );

            RAISE EXCEPTION 'ADIS-15 FAILED';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'ADIS-15 PASSED: NULL invitation rejected.';
        END;


        -- ADIS-16: NULL start date rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[13],
                       inv_id,
                       NULL,
                       CURRENT_DATE + 30,
                       10
                   );

            RAISE EXCEPTION 'ADIS-16 FAILED';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'ADIS-16 PASSED: NULL start date rejected.';
        END;


        -- ADIS-16b: NULL end date rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[14],
                       inv_id,
                       CURRENT_DATE,
                       NULL,
                       10
                   );

            RAISE EXCEPTION 'ADIS-16b FAILED';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'ADIS-16b PASSED: NULL end date rejected.';
        END;


        -- ADIS-16c: NULL percentage rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value
            )
            VALUES (
                       test_accounts[15],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       NULL
                   );

            RAISE EXCEPTION 'ADIS-16c FAILED';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'ADIS-16c PASSED: NULL percentage rejected.';
        END;


        -- ADIS-16d: NULL status rejected
        BEGIN
            INSERT INTO account_discounts (
                account_id,
                invitation_id,
                discount_start_date,
                discount_end_date,
                discount_percentage_value,
                discount_status
            )
            VALUES (
                       test_accounts[16],
                       inv_id,
                       CURRENT_DATE,
                       CURRENT_DATE + 30,
                       10,
                       NULL
                   );

            RAISE EXCEPTION 'ADIS-16d FAILED';

        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'ADIS-16d PASSED: NULL status rejected.';
        END;

    END $$;

ROLLBACK;