CREATE TABLE account_discounts (
    discount_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id BIGINT NOT NULL UNIQUE REFERENCES accounts(account_id),
    invitation_id BIGINT NOT NULL REFERENCES invitations(invitation_id),
    discount_start_date DATE NOT NULL,
    discount_end_date DATE NOT NULL,
    discount_percentage_value NUMERIC(5, 2) NOT NULL
        CHECK (discount_percentage_value > 0 AND discount_percentage_value <= 100),
    discount_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (discount_status IN ('PENDING', 'ACTIVE', 'EXPIRED')),

    CONSTRAINT account_discounts_date_check
        CHECK (discount_end_date >= discount_start_date)
);