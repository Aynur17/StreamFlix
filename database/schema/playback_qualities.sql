CREATE TABLE playback_qualities (
    quality_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    quality_name VARCHAR(10) NOT NULL UNIQUE
        CONSTRAINT playback_qualities_name_check
        CHECK (quality_name in ('SD', 'HD', 'UHD'))
);

-- Enforce case-insensitive uniqueness:
CREATE UNIQUE INDEX playback_qualities_name_unique
    ON playback_qualities (LOWER(quality_name));