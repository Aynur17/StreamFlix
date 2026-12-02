CREATE TABLE subscription_plans (
    plan_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_name VARCHAR(10) NOT NULL UNIQUE REFERENCES playback_qualities(quality_name),
    monthly_price NUMERIC(10, 2) NOT NULL
        CHECK (monthly_price >= 0)
);