/* ---------------------------------------------------------
          REMOVE COMPLETED TITLES FROM WATCHLIST
   ---------------------------------------------------------
   This code automatically removes a title from a profile's
   watchlist when the title has been watched in its entirety:

   Films: .Removed when the film's viewing history is completed.

   Series: .Removed only when every registered episode has a
       completed viewing history for the same profile.
   --------------------------------------------------------- */

/* ------------------------------
        TRIGGER FUNCTION
   ----------------------------*/
CREATE OR REPLACE FUNCTION remove_completed_title_from_watchlist()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
DECLARE
    v_title_type VARCHAR(10); -- v stands for variable
BEGIN
    -- Only act when the viewing record is completed.
    -- Otherwise leave the function
    IF NEW.is_completed = FALSE THEN
        RETURN NEW;
    END IF;

    -- Determine whether the completed title is a film or series.
    SELECT title_type
    INTO v_title_type
    FROM titles
    WHERE title_id = NEW.title_id;

    /* ------------------------------
             FILM COMPLETION
       ---------------------------- */
    IF v_title_type = 'FILM'
        AND NEW.episode_id IS NULL
    THEN

        DELETE FROM watchlists
        WHERE profile_id = NEW.profile_id
          AND title_id = NEW.title_id;

    END IF;

    /* ------------------------------
            SERIES COMPLETION
       --------------------------- */
    IF v_title_type = 'SERIES'
        AND NEW.episode_id IS NOT NULL
    THEN
        -- Confirm the series contains at least one episode
        -- and that no episode remains incomplete for this
        -- profile.
        IF EXISTS (SELECT 1
                   FROM episodes e
                       JOIN seasons s
                           ON e.season_id = s.season_id
                   WHERE s.series_id = NEW.title_id)
            AND NOT EXISTS (SELECT 1
                            FROM episodes e
                                JOIN seasons s
                                    ON e.season_id = s.season_id
                            WHERE s.series_id = NEW.title_id
                              AND NOT EXISTS (SELECT 1
                                              FROM viewing_histories vh
                                              WHERE vh.profile_id = NEW.profile_id
                                                AND vh.title_id = NEW.title_id
                                                AND vh.episode_id = e.episode_id
                                                AND vh.is_completed = TRUE)
                            )
            THEN

            DELETE FROM watchlists
            WHERE profile_id = NEW.profile_id
              AND title_id = NEW.title_id;

        END IF;

    END IF;

    RETURN NEW;

END;
$$;

/* ------------------------------
       TRIGGER DEFINITION
   --------------------------- */
-- This connects our function to the actual database
CREATE TRIGGER trg_remove_completed_title_from_watchlist
    AFTER INSERT OR UPDATE
    ON viewing_histories
    FOR EACH ROW
EXECUTE FUNCTION remove_completed_title_from_watchlist();