CREATE TABLE genres (
    genre_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    genre_name VARCHAR(100) NOT NULL
                    CHECK (genre_name = TRIM(genre_name))
);

-- Enforce case-insensitive uniqueness:
CREATE UNIQUE INDEX genres_name_unique
    ON genres (LOWER(genre_name));