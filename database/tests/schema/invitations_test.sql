BEGIN;

DO $$
    DECLARE
        inviter BIGINT;
        invitee BIGINT;
        other_account BIGINT;
        invitation BIGINT;
        ts TIMESTAMPTZ := CURRENT_TIMESTAMP;
        token VARCHAR(64) := repeat('a', 64);
    BEGIN
        INSERT INTO accounts (email, password_hash)
        VALUES ('inv_inviter_' || txid_current() || '@example.test', 'test_hash')
        RETURNING account_id INTO inviter;

        INSERT INTO accounts (email, password_hash)
        VALUES ('inv_invitee_' || txid_current() || '@example.test', 'test_hash')
        RETURNING account_id INTO invitee;

        INSERT INTO accounts (email, password_hash)
        VALUES ('inv_other_' || txid_current() || '@example.test', 'test_hash')
        RETURNING account_id INTO other_account;

        -- INV-01: Valid PENDING invitation, generated ID and default status
        INSERT INTO invitations (
            inviter_account_id,
            invitation_token_hash,
            expires_at
        )
        VALUES (
                   inviter,
                   token,
                   ts + INTERVAL '7 days'
               )
        RETURNING invitation_id INTO invitation;

        IF invitation IS NULL
            OR invitation <= 0
            OR (SELECT invitation_status
                FROM invitations
                WHERE invitation_id = invitation) <> 'PENDING'
        THEN
            RAISE EXCEPTION 'INV-01 FAILED';
        END IF;

        RAISE NOTICE 'INV-01 PASSED: valid insert, ID generation, default status.';

        -- INV-02: Valid ACCEPTED invitation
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
                   inviter,
                   invitee,
                   repeat('b', 64),
                   'ACCEPTED',
                   ts,
                   ts + INTERVAL '7 days',
                   ts + INTERVAL '1 day'
               );

        RAISE NOTICE 'INV-02 PASSED: accepted invitation inserted.';

        -- INV-03: Valid EXPIRED invitation
        INSERT INTO invitations (
            inviter_account_id,
            invitation_token_hash,
            invitation_status,
            expires_at
        )
        VALUES (
                   inviter,
                   repeat('c', 64),
                   'EXPIRED',
                   ts + INTERVAL '7 days'
               );

        RAISE NOTICE 'INV-03 PASSED: expired invitation inserted.';

        -- INV-04: Invalid status rejected
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                invitation_status,
                expires_at
            )
            VALUES (
                       inviter,
                       repeat('d', 64),
                       'INVALID',
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-04 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-04 PASSED: invalid status rejected.';
        END;

        -- INV-05: Self-invitation rejected
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitee_account_id,
                invitation_token_hash,
                expires_at
            )
            VALUES (
                       inviter,
                       inviter,
                       repeat('e', 64),
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-05 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-05 PASSED: self-invite rejected.';
        END;

        -- INV-06: Expiry must be later than creation
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                created_at,
                expires_at
            )
            VALUES (
                       inviter,
                       repeat('f', 64),
                       ts,
                       ts
                   );

            RAISE EXCEPTION 'INV-06 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-06 PASSED: equal timestamps rejected.';
        END;

        -- INV-07: ACCEPTED status requires invitee
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                invitation_status,
                expires_at,
                accepted_at
            )
            VALUES (
                       inviter,
                       repeat('1', 64),
                       'ACCEPTED',
                       ts + INTERVAL '7 days',
                       ts
                   );

            RAISE EXCEPTION 'INV-07 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-07 PASSED: missing invitee rejected.';
        END;

        -- INV-08: ACCEPTED status requires accepted_at
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitee_account_id,
                invitation_token_hash,
                invitation_status,
                expires_at
            )
            VALUES (
                       inviter,
                       invitee,
                       repeat('2', 64),
                       'ACCEPTED',
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-08 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-08 PASSED: missing accepted_at rejected.';
        END;

        -- INV-09: PENDING status must not have accepted_at
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitee_account_id,
                invitation_token_hash,
                invitation_status,
                expires_at,
                accepted_at
            )
            VALUES (
                       inviter,
                       invitee,
                       repeat('3', 64),
                       'PENDING',
                       ts + INTERVAL '7 days',
                       ts
                   );

            RAISE EXCEPTION 'INV-09 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-09 PASSED: pending with accepted_at rejected.';
        END;

        -- INV-10: EXPIRED status must not have accepted_at
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitee_account_id,
                invitation_token_hash,
                invitation_status,
                expires_at,
                accepted_at
            )
            VALUES (
                       inviter,
                       invitee,
                       repeat('4', 64),
                       'EXPIRED',
                       ts + INTERVAL '7 days',
                       ts
                   );

            RAISE EXCEPTION 'INV-10 FAILED';
        EXCEPTION
            WHEN check_violation THEN
                RAISE NOTICE 'INV-10 PASSED: expired with accepted_at rejected.';
        END;

        -- INV-11: Unique token hash enforced
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                expires_at
            )
            VALUES (
                       inviter,
                       token,
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-11 FAILED';
        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE 'INV-11 PASSED: duplicate token hash rejected.';
        END;

        -- INV-12: Nonexistent inviter FK rejected
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                expires_at
            )
            VALUES (
                       -987654321,
                       repeat('5', 64),
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-12 FAILED';
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE NOTICE 'INV-12 PASSED: invalid inviter FK rejected.';
        END;

        -- INV-13a: NULL inviter rejected
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                expires_at
            )
            VALUES (
                       NULL,
                       repeat('6', 64),
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-13a FAILED';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'INV-13a PASSED: NULL inviter rejected.';
        END;

        -- INV-13b: NULL token rejected
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                expires_at
            )
            VALUES (
                       inviter,
                       NULL,
                       ts + INTERVAL '7 days'
                   );

            RAISE EXCEPTION 'INV-13b FAILED';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'INV-13b PASSED: NULL token rejected.';
        END;

        -- INV-13c: NULL expiry rejected
        BEGIN
            INSERT INTO invitations (
                inviter_account_id,
                invitation_token_hash,
                expires_at
            )
            VALUES (
                       inviter,
                       repeat('7', 64),
                       NULL
                   );

            RAISE EXCEPTION 'INV-13c FAILED';
        EXCEPTION
            WHEN not_null_violation THEN
                RAISE NOTICE 'INV-13c PASSED: NULL expiry rejected.';
        END;
    END $$;

ROLLBACK;