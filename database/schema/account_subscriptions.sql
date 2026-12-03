CREATE TABLE account_subscriptions (
    subscription_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id BIGINT NOT NULL REFERENCES accounts(account_id),
    plan_id BIGINT NOT NULL REFERENCES subscription_plans(plan_id),
    start_date DATE NOT NULL,
    end_date DATE NULL,
    subscription_status VARCHAR(30) NOT NULL
        CHECK (subscription_status IN ('TRIAL', 'ACTIVE', 'CANCELLED')),

    CHECK (end_date IS NULL OR end_date >= start_date)
);