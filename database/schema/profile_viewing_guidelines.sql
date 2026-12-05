CREATE TABLE profile_viewing_guidelines (
    profile_id BIGINT NOT NULL REFERENCES profiles(profile_id),
    guideline_id BIGINT NOT NULL REFERENCES viewing_guidelines(guideline_id),
    is_excluded BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (profile_id, guideline_id)
);