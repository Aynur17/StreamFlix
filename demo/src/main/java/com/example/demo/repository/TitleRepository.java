package com.example.demo.repository;

import com.example.demo.model.Title;

import java.util.List;
import java.util.Optional;

/**
 * Read access to the catalogue, always limited to titles a given age may see.
 */
public interface TitleRepository {

    /**
     * @param maximumAge only titles whose minimum age is at or below this are returned
     * @param titleType  "FILM", "SERIES", or null for both
     */
    List<Title> findVisible(int maximumAge, String titleType, int limit, int offset);

    long countVisible(int maximumAge, String titleType);

    /**
     * @return the title, or empty if it does not exist or the age is not allowed to see it
     */
    Optional<Title> findVisibleById(long titleId, int maximumAge);
}
