CREATE TABLE profile_genres (
    profile_id BIGINT NOT NULL REFERENCES profiles(profile_id),
    genre_id BIGINT NOT NULL REFERENCES genres(genre_id),

    PRIMARY KEY (profile_id, genre_id)
);