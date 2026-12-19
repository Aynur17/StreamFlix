BEGIN;

DO $$
    DECLARE
        v_inviter_account_id BIGINT;
        v_invitee_account_id BIGINT;

        v_second_inviter_account_id BIGINT;
        v_second_invitee_account_id BIGINT;

        v_third_inviter_account_id BIGINT;
        v_third_invitee_account_id BIGINT;

        v_accepted_invitation_id BIGINT;
        v_pending_invitation_id BIGINT;
        v_missing_discount_invitation_id BIGINT;
        v_non_pending_invitation_id BIGINT;

        v_active_discount_count INTEGER;
        v_pending_discount_count INTEGER;

    BEGIN

        ------------------------------------------------------------
        -- PREPARE TEST DATA
        ------------------------------------------------------------

        -- Create the inviter account.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'proc_test_inviter_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_inviter_account_id;

        -- Create the invitee account.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'proc_test_invitee_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_invitee_account_id;

        -- Create a second inviter account.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'proc_test_second_inviter_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_second_inviter_account_id;

        -- Create a second invitee account.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'proc_test_second_invitee_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_second_invitee_account_id;


        ------------------------------------------------------------
        -- CREATE ACCEPTED INVITATION
        ------------------------------------------------------------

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
                   v_inviter_account_id,
                   v_invitee_account_id,
                   'proc_test_accepted_' || txid_current(),
                   'ACCEPTED',
                   CURRENT_TIMESTAMP,
                   CURRENT_TIMESTAMP + INTERVAL '30 days',
                   CURRENT_TIMESTAMP
               )
        RETURNING invitation_id INTO v_accepted_invitation_id;

        -- Create the inviter's pending discount.
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value,
            discount_status
        )
        VALUES (
                   v_inviter_account_id,
                   v_accepted_invitation_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10.00,
                   'PENDING'
               );

        -- Create the invitee's pending discount.
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value,
            discount_status
        )
        VALUES (
                   v_invitee_account_id,
                   v_accepted_invitation_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10.00,
                   'PENDING'
               );


        ------------------------------------------------------------
        -- PROC-ADIS-01
        -- Both discounts are activated for an accepted invitation.
        ------------------------------------------------------------

        CALL activate_invitation_discounts(
                v_accepted_invitation_id
             );

        SELECT COUNT(*)
        INTO v_active_discount_count
        FROM account_discounts
        WHERE invitation_id = v_accepted_invitation_id
          AND account_id IN (
                             v_inviter_account_id,
                             v_invitee_account_id
            )
          AND discount_status = 'ACTIVE';

        IF v_active_discount_count = 2 THEN
            RAISE NOTICE
                'PROC-ADIS-01 PASS: Both inviter and invitee discounts were activated.';
        ELSE
            RAISE EXCEPTION
                'PROC-ADIS-01 FAIL: Both discounts were not activated.';
        END IF;


        ------------------------------------------------------------
        -- PROC-ADIS-02
        -- Nonexistent invitation is rejected.
        ------------------------------------------------------------

        BEGIN
            CALL activate_invitation_discounts(-999999);

            RAISE EXCEPTION
                'PROC-ADIS-02 FAIL: Nonexistent invitation was accepted.';

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLERRM LIKE 'Invitation % does not exist.' THEN
                    RAISE NOTICE
                        'PROC-ADIS-02 PASS: Nonexistent invitation was rejected.';
                ELSE
                    RAISE;
                END IF;
        END;


        ------------------------------------------------------------
        -- PROC-ADIS-03
        -- Pending invitation is rejected.
        ------------------------------------------------------------

        INSERT INTO invitations (
            inviter_account_id,
            invitee_account_id,
            invitation_token_hash,
            invitation_status,
            created_at,
            expires_at
        )
        VALUES (
                   v_second_inviter_account_id,
                   v_second_invitee_account_id,
                   'proc_test_pending_' || txid_current(),
                   'PENDING',
                   CURRENT_TIMESTAMP,
                   CURRENT_TIMESTAMP + INTERVAL '30 days'
               )
        RETURNING invitation_id INTO v_pending_invitation_id;

        BEGIN
            CALL activate_invitation_discounts(
                    v_pending_invitation_id
                 );

            RAISE EXCEPTION
                'PROC-ADIS-03 FAIL: Pending invitation was accepted.';

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLERRM LIKE 'Invitation % has not been accepted.' THEN
                    RAISE NOTICE
                        'PROC-ADIS-03 PASS: Pending invitation was rejected.';
                ELSE
                    RAISE;
                END IF;
        END;


        ------------------------------------------------------------
        -- PROC-ADIS-04
        -- Missing discount record is rejected.
        ------------------------------------------------------------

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
                   v_second_inviter_account_id,
                   v_second_invitee_account_id,
                   'proc_test_missing_discount_' || txid_current(),
                   'ACCEPTED',
                   CURRENT_TIMESTAMP,
                   CURRENT_TIMESTAMP + INTERVAL '30 days',
                   CURRENT_TIMESTAMP
               )
        RETURNING invitation_id INTO v_missing_discount_invitation_id;

        -- Create only one discount record for this invitation.
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value,
            discount_status
        )
        VALUES (
                   v_second_inviter_account_id,
                   v_missing_discount_invitation_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10.00,
                   'PENDING'
               );

        BEGIN
            CALL activate_invitation_discounts(
                    v_missing_discount_invitation_id
                 );

            RAISE EXCEPTION
                'PROC-ADIS-04 FAIL: Invitation with a missing discount was accepted.';

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLERRM LIKE 'Invitation % must have exactly two discount records.' THEN
                    RAISE NOTICE
                        'PROC-ADIS-04 PASS: Missing discount record was rejected.';
                ELSE
                    RAISE;
                END IF;
        END;


        ------------------------------------------------------------
        -- PROC-ADIS-05
        -- Both discounts must be PENDING before activation.
        ------------------------------------------------------------

        -- Create a fresh inviter account for Test 5.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'proc_test_third_inviter_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_third_inviter_account_id;

        -- Create a fresh invitee account for Test 5.
        INSERT INTO accounts (
            email,
            password_hash
        )
        VALUES (
                   'proc_test_third_invitee_' || txid_current() || '@example.com',
                   'test_hash'
               )
        RETURNING account_id INTO v_third_invitee_account_id;

        -- Create an accepted invitation using the fresh accounts.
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
                   v_third_inviter_account_id,
                   v_third_invitee_account_id,
                   'proc_test_non_pending_' || txid_current(),
                   'ACCEPTED',
                   CURRENT_TIMESTAMP,
                   CURRENT_TIMESTAMP + INTERVAL '30 days',
                   CURRENT_TIMESTAMP
               )
        RETURNING invitation_id INTO v_non_pending_invitation_id;

        -- Create one ACTIVE discount and one PENDING discount.
        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value,
            discount_status
        )
        VALUES (
                   v_third_inviter_account_id,
                   v_non_pending_invitation_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10.00,
                   'ACTIVE'
               );

        INSERT INTO account_discounts (
            account_id,
            invitation_id,
            discount_start_date,
            discount_end_date,
            discount_percentage_value,
            discount_status
        )
        VALUES (
                   v_third_invitee_account_id,
                   v_non_pending_invitation_id,
                   CURRENT_DATE,
                   CURRENT_DATE + 30,
                   10.00,
                   'PENDING'
               );

        -- The procedure should reject the invitation discounts
        -- because one of the discounts is already ACTIVE.
        BEGIN
            CALL activate_invitation_discounts(
                    v_non_pending_invitation_id
                 );

            RAISE EXCEPTION
                'PROC-ADIS-05 FAIL: Non-pending discounts were accepted.';

        EXCEPTION
            WHEN OTHERS THEN
                IF SQLERRM LIKE 'Both discounts for invitation % must be PENDING.' THEN
                    RAISE NOTICE
                        'PROC-ADIS-05 PASS: Non-pending discounts were rejected.';
                ELSE
                    RAISE;
                END IF;
        END;

        -- Verify that the PENDING discount was not partially activated.
        SELECT COUNT(*)
        INTO v_pending_discount_count
        FROM account_discounts
        WHERE invitation_id = v_non_pending_invitation_id
          AND discount_status = 'PENDING';

        IF v_pending_discount_count = 1 THEN
            RAISE NOTICE
                'PROC-ADIS-05 PASS: No partial activation occurred.';
        ELSE
            RAISE EXCEPTION
                'PROC-ADIS-05 FAIL: The pending discount was unexpectedly changed.';
        END IF;


        ------------------------------------------------------------
        -- FINAL RESULT
        ------------------------------------------------------------

        RAISE NOTICE
            'RESULT: All 5 invitation discount procedure tests passed.';

    END;
$$;

ROLLBACK;