CREATE TABLE profile_preferences (
    preference_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profile_id BIGINT NOT NULL UNIQUE REFERENCES profiles(profile_id),
    preferred_content_type VARCHAR(10) NOT NULL DEFAULT 'BOTH'
        CHECK (preferred_content_type in ('FILM', 'SERIES', 'BOTH')),
    minimum_age_category_id BIGINT NULL REFERENCES age_categories(age_category_id)
);