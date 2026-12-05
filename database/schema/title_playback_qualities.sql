CREATE TABLE title_playback_qualities (
    title_id BIGINT NOT NULL REFERENCES titles(title_id),
    quality_id BIGINT NOT NULL REFERENCES playback_qualities(quality_id),

    PRIMARY KEY (title_id, quality_id)
);