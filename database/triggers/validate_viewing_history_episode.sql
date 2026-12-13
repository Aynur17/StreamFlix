/*Purpose:
    Ensure that an episode referenced by a viewing history
    belongs to the series identified by the viewing history's title_id.*/

------------------------------------------------------------
-- TRIGGER FUNCTION
------------------------------------------------------------

CREATE OR REPLACE FUNCTION validate_viewing_history_episode()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
DECLARE
    v_episode_series_id BIGINT;
BEGIN

    -- Films do not have an associated episode.
    IF NEW.episode_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- Retrieve the series that owns the referenced episode.
    SELECT s.series_id
    INTO v_episode_series_id
    FROM episodes e
             JOIN seasons s
                  ON e.season_id = s.season_id
    WHERE e.episode_id = NEW.episode_id;

    -- Ensure the episode belongs to the specified series.
    IF NEW.title_id <> v_episode_series_id THEN
        RAISE EXCEPTION
            'Invalid viewing history: episode % does not belong to series %.',
            NEW.episode_id,
            NEW.title_id;
    END IF;

    RETURN NEW;

END;
$$;

------------------------------------------------------------
-- TRIGGER DEFINITION
------------------------------------------------------------

CREATE TRIGGER trg_validate_viewing_history_episode
    BEFORE INSERT OR UPDATE
    ON viewing_histories
    FOR EACH ROW
EXECUTE FUNCTION validate_viewing_history_episode();