CREATE TABLE viewing_guidelines (
    guideline_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    guideline_name VARCHAR(100) NOT NULL
        check (guideline_name = TRIM(guideline_name)),
    description TEXT NULL
);

-- Enforce case-insensitive uniqueness:
CREATE UNIQUE INDEX viewing_guidelines_name_unique
    ON viewing_guidelines (LOWER(guideline_name));