CREATE TABLE title_viewing_guidelines (
    title_id BIGINT NOT NULL REFERENCES titles(title_id),
    guideline_id BIGINT NOT NULL REFERENCES viewing_guidelines(guideline_id),

    PRIMARY KEY (title_id, guideline_id)
);