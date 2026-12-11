CREATE OR REPLACE VIEW mid_level_employee_profile_genres_view AS
SELECT pg.profile_id,
       p.profile_name,
       pg.genre_id
FROM profile_genres pg
    LEFT JOIN profiles p
        ON pg.profile_id = p.profile_id;