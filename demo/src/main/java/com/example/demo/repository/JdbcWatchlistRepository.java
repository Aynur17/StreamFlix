package com.example.demo.repository;

import com.example.demo.model.Title;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * JDBC implementation of WatchlistRepository using Spring's JdbcTemplate.
 */
@Repository
public class JdbcWatchlistRepository implements WatchlistRepository
{
    private final JdbcTemplate jdbcTemplate;

    public JdbcWatchlistRepository(JdbcTemplate jdbcTemplate)
    {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    public List<Title> findTitlesByProfileId(long profileId, int maximumAge)
    {
        return this.jdbcTemplate.query("""
                        SELECT t.title_id, t.name, t.description, t.release_date, t.title_type,
                               ac.category_name, ac.minimum_age
                        FROM watchlists w
                        JOIN titles t ON t.title_id = w.title_id
                        JOIN age_categories ac ON ac.age_category_id = t.age_category_id
                        WHERE w.profile_id = ? AND ac.minimum_age <= ?
                        ORDER BY w.added_at DESC, w.watchlist_id DESC
                        """,
                JdbcTitleRepository.TITLE_ROW_MAPPER,
                profileId, maximumAge);
    }

    @Override
    public boolean isOnWatchlist(long profileId, long titleId)
    {
        Boolean result = this.jdbcTemplate.queryForObject(
                "SELECT EXISTS (SELECT 1 FROM watchlists WHERE profile_id = ? AND title_id = ?)",
                Boolean.class,
                profileId, titleId);

        return Boolean.TRUE.equals(result);
    }

    @Override
    public void add(long profileId, long titleId)
    {
        this.jdbcTemplate.update(
                "INSERT INTO watchlists (profile_id, title_id) VALUES (?, ?)",
                profileId, titleId);
    }

    @Override
    public boolean remove(long profileId, long titleId)
    {
        int rows = this.jdbcTemplate.update(
                "DELETE FROM watchlists WHERE profile_id = ? AND title_id = ?",
                profileId, titleId);

        return rows > 0;
    }
}
