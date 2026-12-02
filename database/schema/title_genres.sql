CREATE TABLE title_genres (
    title_id BIGINT NOT NULL REFERENCES titles(title_id),
    genre_id BIGINT NOT NULL REFERENCES genres(genre_id),

    PRIMARY KEY (title_id, genre_id)
);