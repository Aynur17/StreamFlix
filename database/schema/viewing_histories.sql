CREATE TABLE viewing_histories (
    viewing_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profile_id BIGINT NOT NULL REFERENCES profiles(profile_id),
    title_id BIGINT NOT NULL REFERENCES titles(title_id),
    episode_id BIGINT NULL REFERENCES episodes(episode_id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    duration_watched INTEGER NOT NULL
        CHECK (duration_watched >= 0),
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    last_position INTEGER NOT NULL DEFAULT 0
        CHECK (last_position >= 0),
    auto_continued BOOLEAN NOT NULL DEFAULT TRUE
);