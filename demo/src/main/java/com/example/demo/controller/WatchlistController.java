package com.example.demo.controller;

import com.example.demo.dto.TitleResponse;
import com.example.demo.exception.InvalidInputException;
import com.example.demo.service.WatchlistService;
import org.springframework.web.bind.annotation.*;
import com.example.demo.dto.WatchlistRequest;
import org.springframework.http.HttpStatus;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/accounts/{accountId}/profiles/{profileId}/watchlist")
public class WatchlistController
{
    private final WatchlistService watchlistService;

    public WatchlistController(WatchlistService watchlistService)
    {
        this.watchlistService = watchlistService;
    }

    @GetMapping
    public List<TitleResponse> getWatchlist(
            @PathVariable("accountId") long accountId,
            @PathVariable("profileId") long profileId)
    {
        return this.watchlistService
                .getWatchlist(accountId, profileId)
                .stream()
                .map(TitleResponse::from)
                .toList();
    }


    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public void addTitle(
            @PathVariable("accountId") long accountId,
            @PathVariable("profileId") long profileId,
            @RequestBody WatchlistRequest request)
    {
        if (request.titleId() == null || request.titleId() <= 0)
        {
            throw new InvalidInputException(
                    Map.of("titleId", "A valid title ID is required."));
        }

        this.watchlistService.addTitle(accountId, profileId, request.titleId());
    }

    @DeleteMapping("/{titleId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeTitle(
            @PathVariable("accountId") long accountId,
            @PathVariable("profileId") long profileId,
            @PathVariable("titleId") long titleId)
    {
        this.watchlistService.removeTitle(accountId, profileId, titleId);
    }
}