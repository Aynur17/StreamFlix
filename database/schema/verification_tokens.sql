CREATE TABLE verification_tokens (
    token_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id BIGINT NOT NULL REFERENCES accounts(account_id),
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    token_type VARCHAR(20) NOT NULL
        CHECK (token_type IN ('ACTIVATION', 'RECOVERY')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL,
    used_at TIMESTAMPTZ NULL,

    CONSTRAINT verification_tokens_expiry_check
        CHECK (expires_at > created_at),

    CONSTRAINT verification_tokens_used_at_check
        CHECK (used_at IS NULL OR used_at >= created_at)
);

-- Index to help PostgreSQL find the matching rows without having to scan the entire table.
CREATE INDEX idx_verification_tokens_account_id
    ON verification_tokens(account_id);