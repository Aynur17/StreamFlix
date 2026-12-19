package com.example.demo.controller;

import com.example.demo.dto.PageResponse;
import com.example.demo.exception.InvalidInputException;
import com.example.demo.exception.ResourceNotFoundException;
import com.example.demo.model.Title;
import com.example.demo.service.CatalogueService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(CatalogueController.class)
class CatalogueControllerTest
{
    private static final String TITLES_URL = "/api/v1/accounts/1/profiles/5/titles";

    private static final Title INCEPTION =
            new Title(1L, "Inception", "A thief who steals secrets through dreams.",
                    LocalDate.of(2010, 7, 16), "FILM", "12", 12);

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private CatalogueService catalogueService;

    @Test
    void getTitles_returnsPageWithItems() throws Exception
    {
        when(this.catalogueService.getTitlesForProfile(1L, 5L, null, null, 0, 20))
                .thenReturn(PageResponse.of(List.of(INCEPTION), 0, 20, 1));

        this.mockMvc.perform(get(TITLES_URL))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[0].id").value(1))
                .andExpect(jsonPath("$.items[0].name").value("Inception"))
                .andExpect(jsonPath("$.items[0].releaseDate").value("2010-07-16"))
                .andExpect(jsonPath("$.items[0].ageCategory").value("12"))
                .andExpect(jsonPath("$.page").value(0))
                .andExpect(jsonPath("$.totalItems").value(1))
                .andExpect(jsonPath("$.totalPages").value(1));
    }

    @Test
    void getTitles_passesFilterAndPagingParameters() throws Exception
    {
        when(this.catalogueService.getTitlesForProfile(1L, 5L, "film", null, 1, 5))
                .thenReturn(PageResponse.of(List.of(), 1, 5, 3));

        this.mockMvc.perform(get(TITLES_URL)
                        .param("type", "film")
                        .param("page", "1")
                        .param("size", "5"))
                .andExpect(status().isOk());

        verify(this.catalogueService).getTitlesForProfile(1L, 5L, "film", null, 1, 5);
    }

    @Test
    void getTitles_passesSearchParameter() throws Exception
    {
        when(this.catalogueService.getTitlesForProfile(1L, 5L, null, "avatar", 0, 20))
                .thenReturn(PageResponse.of(List.of(), 0, 20, 0));

        this.mockMvc.perform(get(TITLES_URL)
                        .param("search", "avatar"))
                .andExpect(status().isOk());

        verify(this.catalogueService).getTitlesForProfile(1L, 5L, null, "avatar", 0, 20);
    }

    @Test
    void getTitles_nonNumericPage_returns400() throws Exception
    {
        this.mockMvc.perform(get(TITLES_URL).param("page", "abc"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.title").value("Invalid parameter"));

        verifyNoInteractions(this.catalogueService);
    }

    @Test
    void getTitles_invalidType_returns400WithFieldErrors() throws Exception
    {
        when(this.catalogueService.getTitlesForProfile(1L, 5L, "MUSIC", null, 0, 20))
                .thenThrow(new InvalidInputException(Map.of("type", "Type must be FILM or SERIES.")));

        this.mockMvc.perform(get(TITLES_URL).param("type", "MUSIC"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.type").value("Type must be FILM or SERIES."));
    }

    @Test
    void getTitles_unknownProfile_returns404() throws Exception
    {
        when(this.catalogueService.getTitlesForProfile(1L, 5L, null, null, 0, 20))
                .thenThrow(new ResourceNotFoundException("Profile 5 does not exist in account 1."));

        this.mockMvc.perform(get(TITLES_URL))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.status").value(404));
    }

    @Test
    void getTitle_allowed_returnsTitle() throws Exception
    {
        when(this.catalogueService.getTitleForProfile(1L, 5L, 1L)).thenReturn(INCEPTION);

        this.mockMvc.perform(get(TITLES_URL + "/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Inception"))
                .andExpect(jsonPath("$.type").value("FILM"));
    }

    @Test
    void getTitle_notAvailableForProfile_returns404() throws Exception
    {
        when(this.catalogueService.getTitleForProfile(1L, 5L, 3L))
                .thenThrow(new ResourceNotFoundException("Title 3 is not available for profile 5."));

        this.mockMvc.perform(get(TITLES_URL + "/3"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.detail").value("Title 3 is not available for profile 5."));
    }
}
