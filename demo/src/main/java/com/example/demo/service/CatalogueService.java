package com.example.demo.service;

import com.example.demo.dto.PageResponse;
import com.example.demo.exception.InvalidInputException;
import com.example.demo.exception.ResourceNotFoundException;
import com.example.demo.model.Profile;
import com.example.demo.model.Title;
import com.example.demo.repository.TitleRepository;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Shows each profile only the part of the catalogue its age category allows.
 *
 * The profile's age category is a hard ceiling: preferences (added later) may narrow
 * the results further, but must never let a profile see a title above this age.
 */
@Service
public class CatalogueService
{
    static final int MAX_PAGE_SIZE = 100;
    private static final Set<String> TITLE_TYPES = Set.of("FILM", "SERIES");

    private final ProfileService profileService;
    private final TitleRepository titleRepository;

    public CatalogueService(ProfileService profileService, TitleRepository titleRepository)
    {
        this.profileService = profileService;
        this.titleRepository = titleRepository;
    }

    public PageResponse<Title> getTitlesForProfile(long accountId, long profileId, String type, String search, int page, int size)
    {
        String titleType = this.validateListRequest(type, page, size);
        int maximumAge = this.profileService.getProfile(accountId, profileId).minimumAge();

        List<Title> titles = this.titleRepository.findVisible(
                maximumAge, titleType, search, size, page * size);

        long total = this.titleRepository.countVisible(maximumAge, titleType, search);

        return PageResponse.of(titles, page, size, total);
    }

    public Title getTitleForProfile(long accountId, long profileId, long titleId)
    {
        Profile profile = this.profileService.getProfile(accountId, profileId);

        // A title the profile may not see gets the same 404 as one that does not exist,
        // so the API does not reveal which age-restricted titles are in the catalogue.
        return this.titleRepository.findVisibleById(titleId, profile.minimumAge())
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Title " + titleId + " is not available for profile " + profileId + "."));
    }

    /**
     * @return the normalised title type ("FILM", "SERIES" or null for both)
     */
    private String validateListRequest(String type, int page, int size)
    {
        Map<String, String> errors = new LinkedHashMap<>();

        String titleType = type == null || type.isBlank() ? null : type.trim().toUpperCase(Locale.ROOT);
        if (titleType != null && !TITLE_TYPES.contains(titleType))
        {
            errors.put("type", "Type must be FILM or SERIES.");
        }
        if (page < 0)
        {
            errors.put("page", "Page must be 0 or higher.");
        }
        if (size < 1 || size > MAX_PAGE_SIZE)
        {
            errors.put("size", "Size must be between 1 and " + MAX_PAGE_SIZE + ".");
        }

        if (!errors.isEmpty())
        {
            throw new InvalidInputException(errors);
        }

        return titleType;
    }
}
