package com.example.demo.service;

import com.example.demo.exception.ConflictException;
import com.example.demo.exception.ResourceNotFoundException;
import com.example.demo.model.Profile;
import com.example.demo.model.Title;
import com.example.demo.repository.WatchlistRepository;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * Business rules for a profile's watchlist.
 *
 * Every operation first checks that the profile belongs to the account, so one account can
 * never read or change another account's watchlists. Like the catalogue, the profile's age
 * category is a hard ceiling: a profile can only add, and only sees, titles it may watch.
 */
@Service
public class WatchlistService
{
    private final ProfileService profileService;
    private final CatalogueService catalogueService;
    private final WatchlistRepository watchlistRepository;

    public WatchlistService(ProfileService profileService, CatalogueService catalogueService,
                            WatchlistRepository watchlistRepository)
    {
        this.profileService = profileService;
        this.catalogueService = catalogueService;
        this.watchlistRepository = watchlistRepository;
    }

    /**
     * @return the titles on the watchlist, most recently added first
     */
    public List<Title> getWatchlist(long accountId, long profileId)
    {
        Profile profile = this.profileService.getProfile(accountId, profileId);

        // Filtering by age here too covers a profile whose age category was lowered
        // after titles were added: those titles stay stored but are no longer shown.
        return this.watchlistRepository.findTitlesByProfileId(profileId, profile.minimumAge());
    }

    public void addTitle(long accountId, long profileId, long titleId)
    {
        // Checks the profile belongs to the account and that the title exists and is
        // allowed for the profile's age; both cases give a 404, just like the catalogue.
        this.catalogueService.getTitleForProfile(accountId, profileId, titleId);

        if (this.watchlistRepository.isOnWatchlist(profileId, titleId))
        {
            throw this.alreadyOnWatchlist(profileId, titleId);
        }

        try
        {
            this.watchlistRepository.add(profileId, titleId);
        }
        catch (DuplicateKeyException exception)
        {
            // Another request added the same title between our check and the insert.
            throw this.alreadyOnWatchlist(profileId, titleId);
        }
    }

    public void removeTitle(long accountId, long profileId, long titleId)
    {
        this.profileService.getProfile(accountId, profileId);

        if (!this.watchlistRepository.remove(profileId, titleId))
        {
            throw new ResourceNotFoundException(
                    "Title " + titleId + " is not on the watchlist of profile " + profileId + ".");
        }
    }

    private ConflictException alreadyOnWatchlist(long profileId, long titleId)
    {
        return new ConflictException(
                "Title " + titleId + " is already on the watchlist of profile " + profileId + ".");
    }
}
