BEGIN;

DO $$
    DECLARE
        test_account BIGINT;
        other_account BIGINT;
        activation_token BIGINT;
        recovery_token BIGINT;
        ts TIMESTAMPTZ := CURRENT_TIMESTAMP;
        token_hash_activation VARCHAR(255) := 'vt_activation_' || txid_current();
        token_hash_recovery VARCHAR(255) := 'vt_recovery_' || txid_current();
    BEGIN
        -- Create test accounts
        INSERT INTO accounts(email, password_hash)
        VALUES ('vt_account_' || txid_current() || '@example.test', 'test_hash')
        RETURNING account_id INTO test_account;

        INSERT INTO accounts(email, password_hash)
        VALUES ('vt_other_' || txid_current() || '@example.test', 'test_hash')
        RETURNING account_id INTO other_account;


        -- VT-01: Valid ACTIVATION token, automatic ID generation,
        -- default created_at, and NULL used_at
        INSERT INTO verification_tokens(account_id, token_hash, token_type, expires_at)
        VALUES (test_account, token_hash_activation, 'ACTIVATION', ts + INTERVAL '1 day')
        RETURNING token_id INTO activation_token;

        IF activation_token IS NULL
            OR activation_token <= 0
            OR (SELECT token_type FROM verification_tokens
                WHERE token_id = activation_token) <> 'ACTIVATION'
            OR (SELECT created_at FROM verification_tokens
                WHERE token_id = activation_token) IS NULL
            OR (SELECT used_at FROM verification_tokens
                WHERE token_id = activation_token) IS NOT NULL
        THEN
            RAISE EXCEPTION 'VT-01 FAILED';
        END IF;

        RAISE NOTICE 'VT-01 PASSED: valid ACTIVATION token, ID generation, default created_at, and NULL used_at.';


        -- VT-02: Valid RECOVERY token
        INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
        VALUES (test_account, token_hash_recovery, 'RECOVERY', ts, ts + INTERVAL '1 hour')
        RETURNING token_id INTO recovery_token;

        IF recovery_token IS NULL
            OR (SELECT token_type FROM verification_tokens
                WHERE token_id = recovery_token) <> 'RECOVERY'
        THEN
            RAISE EXCEPTION 'VT-02 FAILED';
        END IF;

        RAISE NOTICE 'VT-02 PASSED: valid RECOVERY token inserted.';


        -- VT-03: Used token with valid used_at timestamp
        INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at, used_at)
        VALUES (test_account, 'vt_used_' || txid_current(), 'RECOVERY',
                ts, ts + INTERVAL '1 hour', ts + INTERVAL '30 minutes');

        RAISE NOTICE 'VT-03 PASSED: used token with valid used_at accepted.';


        -- VT-04: Invalid token type rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, 'vt_invalid_type_' || txid_current(), 'INVALID',
                    ts, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-04 FAILED';
        EXCEPTION WHEN check_violation THEN
            RAISE NOTICE 'VT-04 PASSED: invalid token type rejected.';
        END;


        -- VT-05: Expiration equal to creation timestamp rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, 'vt_equal_expiry_' || txid_current(), 'ACTIVATION',
                    ts, ts);

            RAISE EXCEPTION 'VT-05 FAILED';
        EXCEPTION WHEN check_violation THEN
            RAISE NOTICE 'VT-05 PASSED: equal creation and expiration timestamps rejected.';
        END;


        -- VT-06: Expiration earlier than creation timestamp rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, 'vt_earlier_expiry_' || txid_current(), 'ACTIVATION',
                    ts, ts - INTERVAL '1 hour');

            RAISE EXCEPTION 'VT-06 FAILED';
        EXCEPTION WHEN check_violation THEN
            RAISE NOTICE 'VT-06 PASSED: expiration before creation rejected.';
        END;


        -- VT-07: used_at earlier than created_at rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at, used_at)
            VALUES (test_account, 'vt_earlier_used_' || txid_current(), 'RECOVERY',
                    ts, ts + INTERVAL '1 day', ts - INTERVAL '1 hour');

            RAISE EXCEPTION 'VT-07 FAILED';
        EXCEPTION WHEN check_violation THEN
            RAISE NOTICE 'VT-07 PASSED: used_at before created_at rejected.';
        END;


        -- VT-08: Duplicate token hash rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, token_hash_activation, 'ACTIVATION',
                    ts, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-08 FAILED';
        EXCEPTION WHEN unique_violation THEN
            RAISE NOTICE 'VT-08 PASSED: duplicate token hash rejected.';
        END;


        -- VT-09: Nonexistent account ID rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (-987654321, 'vt_invalid_account_' || txid_current(), 'ACTIVATION',
                    ts, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-09 FAILED';
        EXCEPTION WHEN foreign_key_violation THEN
            RAISE NOTICE 'VT-09 PASSED: nonexistent account rejected.';
        END;


        -- VT-10: NULL account_id rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (NULL, 'vt_null_account_' || txid_current(), 'ACTIVATION',
                    ts, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-10 FAILED';
        EXCEPTION WHEN not_null_violation THEN
            RAISE NOTICE 'VT-10 PASSED: NULL account_id rejected.';
        END;


        -- VT-11: NULL token_hash rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, NULL, 'ACTIVATION', ts, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-11 FAILED';
        EXCEPTION WHEN not_null_violation THEN
            RAISE NOTICE 'VT-11 PASSED: NULL token_hash rejected.';
        END;


        -- VT-12: NULL token_type rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, 'vt_null_type_' || txid_current(), NULL,
                    ts, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-12 FAILED';
        EXCEPTION WHEN not_null_violation THEN
            RAISE NOTICE 'VT-12 PASSED: NULL token_type rejected.';
        END;


        -- VT-13: NULL created_at rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, 'vt_null_created_' || txid_current(), 'ACTIVATION',
                    NULL, ts + INTERVAL '1 day');

            RAISE EXCEPTION 'VT-13 FAILED';
        EXCEPTION WHEN not_null_violation THEN
            RAISE NOTICE 'VT-13 PASSED: NULL created_at rejected.';
        END;


        -- VT-14: NULL expires_at rejected
        BEGIN
            INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at)
            VALUES (test_account, 'vt_null_expiry_' || txid_current(), 'ACTIVATION',
                    ts, NULL);

            RAISE EXCEPTION 'VT-14 FAILED';
        EXCEPTION WHEN not_null_violation THEN
            RAISE NOTICE 'VT-14 PASSED: NULL expires_at rejected.';
        END;


        -- VT-15: NULL used_at accepted for an unused token
        INSERT INTO verification_tokens(account_id, token_hash, token_type, created_at, expires_at, used_at)
        VALUES (other_account, 'vt_null_used_' || txid_current(), 'RECOVERY',
                ts, ts + INTERVAL '1 day', NULL);

        RAISE NOTICE 'VT-15 PASSED: NULL used_at accepted for an unused token.';

    END $$;

ROLLBACK;