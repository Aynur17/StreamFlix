package com.example.demo.model;

import java.time.LocalDate;

/**
 * A film or series in the catalogue, with its age classification.
 */
public record Title(
        long titleId,
        String name,
        String description,
        LocalDate releaseDate,
        String titleType,
        String ageCategoryName,
        int minimumAge
) {
}
