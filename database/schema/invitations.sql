CREATE TABLE invitations (
    invitation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inviter_account_id BIGINT NOT NULL REFERENCES accounts(account_id),
    invitee_account_id BIGINT NULL REFERENCES accounts(account_id),
    invitation_token_hash VARCHAR(64) NOT NULL UNIQUE,
    invitation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (invitation_status IN ('PENDING', 'ACCEPTED', 'EXPIRED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL,
    accepted_at TIMESTAMPTZ NULL,

    CONSTRAINT invitations_different_accounts_check
        CHECK (invitee_account_id IS NULL OR inviter_account_id <> invitee_account_id),

    CONSTRAINT invitations_expiry_check
        CHECK (expires_at > created_at),

    CONSTRAINT invitations_acceptance_check
        CHECK ((invitation_status = 'ACCEPTED' AND invitee_account_id IS NOT NULL AND accepted_at IS NOT NULL)
                                         OR
               (invitation_status IN ('PENDING', 'EXPIRED') AND accepted_at IS NULL))
);