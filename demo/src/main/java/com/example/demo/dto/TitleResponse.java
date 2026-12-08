package com.example.demo.dto;

import com.example.demo.model.Title;

/**
 * Response body for a catalogue title.
 * The release date is sent as an ISO string (e.g. "2010-07-16") so every data format shows it the same way.
 */
public record TitleResponse(
        long id,
        String name,
        String description,
        String releaseDate,
        String type,
        String ageCategory,
        int minimumAge
)
{
    public static TitleResponse from(Title title)
    {
        return new TitleResponse(
                title.titleId(),
                title.name(),
                title.description(),
                title.releaseDate() == null ? null : title.releaseDate().toString(),
                title.titleType(),
                title.ageCategoryName(),
                title.minimumAge()
        );
    }
}
