CREATE TABLE payments (
    payment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subscription_id BIGINT NOT NULL REFERENCES account_subscriptions(subscription_id),
    payment_date DATE NOT NULL,
    amount NUMERIC(10, 2) NOT NULL
        CHECK (amount >= 0),
    applied_discount NUMERIC(10, 2) NOT NULL DEFAULT 0
        CHECK (applied_discount >= 0),
    payment_status VARCHAR(20) NOT NULL
        CHECK (payment_status IN ('PAID', 'OPEN', 'FAILED'))
);