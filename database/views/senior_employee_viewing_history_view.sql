CREATE OR REPLACE VIEW senior_employee_viewing_history_view AS
SELECT a.account_id,
       a.email,
       a.account_status,
       p.profile_id,
       p.profile_name,
       vh.viewing_id,
       t.title_id,
       t.name AS title_name,
       t.title_type,
       e.episode_id,
       e.episode_number,
       e.name AS episode_name,
       vh.started_at,
       vh.duration_watched,
       vh.is_completed,
       vh.last_position,
       vh.auto_continued
FROM viewing_histories vh
    JOIN profiles p
        ON vh.profile_id = p.profile_id
    JOIN accounts a
        ON p.account_id = a.account_id
    JOIN titles t
        ON vh.title_id = t.title_id
    LEFT JOIN episodes e
        ON vh.episode_id = e.episode_id;