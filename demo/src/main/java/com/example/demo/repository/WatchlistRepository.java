package com.example.demo.repository;

import com.example.demo.model.Title;

import java.util.List;

/**
 * Data access for watchlists (the watchlists table: one row per profile and title).
 */
public interface WatchlistRepository
{
    /**
     * @param maximumAge only titles whose minimum age is at or below this are returned
     * @return the titles on the profile's watchlist, most recently added first
     */
    List<Title> findTitlesByProfileId(long profileId, int maximumAge);

    boolean isOnWatchlist(long profileId, long titleId);

    void add(long profileId, long titleId);

    /**
     * @return true if the title was removed, false if it was not on the watchlist
     */
    boolean remove(long profileId, long titleId);
}
