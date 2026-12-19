package com.example.demo.repository;

import com.example.demo.model.Title;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * JDBC implementation of TitleRepository using Spring's JdbcTemplate.
 */
@Repository
public class JdbcTitleRepository implements TitleRepository
{
    private static final String SELECT_TITLE = """
            SELECT t.title_id, t.name, t.description, t.release_date, t.title_type,
                   ac.category_name, ac.minimum_age
            FROM titles t
            JOIN age_categories ac ON ac.age_category_id = t.age_category_id
            """;

    private static final String COUNT_TITLES = """
            SELECT COUNT(*)
            FROM titles t
            JOIN age_categories ac ON ac.age_category_id = t.age_category_id
            """;

    // Package-private so JdbcWatchlistRepository can map titles the same way.
    static final RowMapper<Title> TITLE_ROW_MAPPER = (resultSet, rowNumber) ->
    {
        Date releaseDate = resultSet.getDate("release_date");

        return new Title(
                resultSet.getLong("title_id"),
                resultSet.getString("name"),
                resultSet.getString("description"),
                releaseDate == null ? null : releaseDate.toLocalDate(),
                resultSet.getString("title_type"),
                resultSet.getString("category_name"),
                resultSet.getInt("minimum_age")
        );
    };

    private final JdbcTemplate jdbcTemplate;

    public JdbcTitleRepository(JdbcTemplate jdbcTemplate)
    {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    public List<Title> findVisible(
            int maximumAge,
            String titleType,
            String search,
            int limit,
            int offset)
    {
        List<Object> arguments = new ArrayList<>();

        String sql = SELECT_TITLE
                + this.visibleWhereClause(maximumAge, titleType, search, arguments)
                + " ORDER BY t.name, t.title_id LIMIT ? OFFSET ?";

        arguments.add(limit);
        arguments.add(offset);

        return this.jdbcTemplate.query(sql, TITLE_ROW_MAPPER, arguments.toArray());
    }

    @Override
    public long countVisible(int maximumAge, String titleType, String search)
    {
        List<Object> arguments = new ArrayList<>();

        String sql = COUNT_TITLES
                + this.visibleWhereClause(maximumAge, titleType, search, arguments);

        Long count = this.jdbcTemplate.queryForObject(sql, Long.class, arguments.toArray());

        return count == null ? 0 : count;
    }

    @Override
    public Optional<Title> findVisibleById(long titleId, int maximumAge)
    {
        List<Title> titles = this.jdbcTemplate.query(
                SELECT_TITLE + "WHERE t.title_id = ? AND ac.minimum_age <= ?",
                TITLE_ROW_MAPPER,
                titleId, maximumAge);

        return titles.stream().findFirst();
    }

    /**
     * Builds the shared WHERE clause so the list and the count always use the same filters.
     */
    private String visibleWhereClause(
            int maximumAge,
            String titleType,
            String search,
            List<Object> arguments)
    {
        StringBuilder where = new StringBuilder("WHERE ac.minimum_age <= ?");
        arguments.add(maximumAge);

        if (titleType != null)
        {
            where.append(" AND t.title_type = ?");
            arguments.add(titleType);
        }

        if (search != null && !search.isBlank())
        {
            where.append(" AND t.name ILIKE ?");
            arguments.add("%" + search.trim() + "%");
        }

        return where.toString();
    }
}
