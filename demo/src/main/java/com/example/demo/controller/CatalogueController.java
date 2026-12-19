package com.example.demo.controller;

import com.example.demo.dto.PageResponse;
import com.example.demo.dto.TitleResponse;
import com.example.demo.service.CatalogueService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * The catalogue as a profile sees it: only titles its age category allows.
 */
@RestController
@RequestMapping("/api/v1/accounts/{accountId}/profiles/{profileId}/titles")
public class CatalogueController
{
    private final CatalogueService catalogueService;

    public CatalogueController(CatalogueService catalogueService)
    {
        this.catalogueService = catalogueService;
    }

    @GetMapping
    public PageResponse<TitleResponse> getTitles(
            @PathVariable("accountId") long accountId,
            @PathVariable("profileId") long profileId,
            @RequestParam(name = "type", required = false) String type,
            @RequestParam(name = "search", required = false) String search,
            @RequestParam(name = "page", defaultValue = "0") int page,
            @RequestParam(name = "size", defaultValue = "20") int size)
    {
        return this.catalogueService.getTitlesForProfile(
                        accountId, profileId, type, search, page, size)
                .map(TitleResponse::from);
    }

    @GetMapping("/{titleId}")
    public TitleResponse getTitle(@PathVariable("accountId") long accountId,
                                  @PathVariable("profileId") long profileId,
                                  @PathVariable("titleId") long titleId)
    {
        return TitleResponse.from(this.catalogueService.getTitleForProfile(accountId, profileId, titleId));
    }
}
