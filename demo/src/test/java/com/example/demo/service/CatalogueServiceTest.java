package com.example.demo.service;

import com.example.demo.dto.PageResponse;
import com.example.demo.exception.InvalidInputException;
import com.example.demo.exception.ResourceNotFoundException;
import com.example.demo.model.Profile;
import com.example.demo.model.Title;
import com.example.demo.repository.TitleRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class CatalogueServiceTest
{
    private static final long ACCOUNT_ID = 1L;
    private static final long PROFILE_ID = 5L;

    private static final Profile TWELVE_PLUS_PROFILE =
            new Profile(PROFILE_ID, ACCOUNT_ID, "Kids", 4L, "12", 12, null);

    private static final Title INCEPTION =
            new Title(1L, "Inception", null, LocalDate.of(2010, 7, 16), "FILM", "12", 12);

    private static final Title FROZEN =
            new Title(2L, "Frozen", null, LocalDate.of(2013, 11, 27), "FILM", "AL", 0);

    @Mock
    private ProfileService profileService;

    @Mock
    private TitleRepository titleRepository;

    @InjectMocks
    private CatalogueService catalogueService;

    // --- Listing titles ---

    @Test
    void getTitles_usesProfileAgeAsCeiling()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisible(12, null, null, 20, 0))
                .thenReturn(List.of(FROZEN, INCEPTION));

        when(this.titleRepository.countVisible(12, null, null))
                .thenReturn(2L);

        PageResponse<Title> result =
                this.catalogueService.getTitlesForProfile(
                        ACCOUNT_ID, PROFILE_ID, null, null, 0, 20);

        assertThat(result.items()).containsExactly(FROZEN, INCEPTION);
        assertThat(result.totalItems()).isEqualTo(2);
        assertThat(result.totalPages()).isEqualTo(1);
    }

    @Test
    void getTitles_calculatesOffsetAndTotalPages()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisible(12, null, null, 10, 20))
                .thenReturn(List.of(INCEPTION));

        when(this.titleRepository.countVisible(12, null, null))
                .thenReturn(45L);

        PageResponse<Title> result =
                this.catalogueService.getTitlesForProfile(
                        ACCOUNT_ID, PROFILE_ID, null, null, 2, 10);

        assertThat(result.page()).isEqualTo(2);
        assertThat(result.size()).isEqualTo(10);
        assertThat(result.totalPages()).isEqualTo(5);
    }

    @Test
    void getTitles_emptyCatalogue_hasZeroPages()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisible(12, null, null, 20, 0))
                .thenReturn(List.of());

        when(this.titleRepository.countVisible(12, null, null))
                .thenReturn(0L);

        PageResponse<Title> result =
                this.catalogueService.getTitlesForProfile(
                        ACCOUNT_ID, PROFILE_ID, null, null, 0, 20);

        assertThat(result.items()).isEmpty();
        assertThat(result.totalPages()).isZero();
    }

    @Test
    void getTitles_typeIsCaseInsensitive()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisible(12, "FILM", null, 20, 0))
                .thenReturn(List.of(INCEPTION));

        when(this.titleRepository.countVisible(12, "FILM", null))
                .thenReturn(1L);

        this.catalogueService.getTitlesForProfile(
                ACCOUNT_ID, PROFILE_ID, " film ", null, 0, 20);

        verify(this.titleRepository).findVisible(12, "FILM", null, 20, 0);
    }

    @Test
    void getTitles_blankTypeMeansBothTypes()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisible(12, null, null, 20, 0))
                .thenReturn(List.of());

        when(this.titleRepository.countVisible(12, null, null))
                .thenReturn(0L);

        this.catalogueService.getTitlesForProfile(
                ACCOUNT_ID, PROFILE_ID, "   ", null, 0, 20);

        verify(this.titleRepository).findVisible(12, null, null, 20, 0);
    }

    @Test
    void getTitles_passesSearchToRepository()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisible(12, null, "avatar", 20, 0))
                .thenReturn(List.of(INCEPTION));

        when(this.titleRepository.countVisible(12, null, "avatar"))
                .thenReturn(1L);

        this.catalogueService.getTitlesForProfile(
                ACCOUNT_ID, PROFILE_ID, null, "avatar", 0, 20);

        verify(this.titleRepository).findVisible(12, null, "avatar", 20, 0);
        verify(this.titleRepository).countVisible(12, null, "avatar");
    }

    @Test
    void getTitles_invalidParameters_reportsAllErrors()
    {
        assertThatThrownBy(() ->
                this.catalogueService.getTitlesForProfile(
                        ACCOUNT_ID, PROFILE_ID, "MUSIC", null, -1, 0))
                .isInstanceOfSatisfying(InvalidInputException.class, exception ->
                        assertThat(exception.getFieldErrors())
                                .containsOnlyKeys("type", "page", "size"));

        verifyNoInteractions(this.profileService, this.titleRepository);
    }

    @Test
    void getTitles_sizeAboveMaximum_throwsInvalidInput()
    {
        assertThatThrownBy(() ->
                this.catalogueService.getTitlesForProfile(
                        ACCOUNT_ID, PROFILE_ID, null, null, 0,
                        CatalogueService.MAX_PAGE_SIZE + 1))
                .isInstanceOfSatisfying(InvalidInputException.class, exception ->
                        assertThat(exception.getFieldErrors()).containsOnlyKeys("size"));
    }

    @Test
    void getTitles_unknownProfile_throwsNotFoundWithoutQueryingTitles()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, 99L))
                .thenThrow(new ResourceNotFoundException(
                        "Profile 99 does not exist in account 1."));

        assertThatThrownBy(() ->
                this.catalogueService.getTitlesForProfile(
                        ACCOUNT_ID, 99L, null, null, 0, 20))
                .isInstanceOf(ResourceNotFoundException.class);

        verifyNoInteractions(this.titleRepository);
    }

    // --- Single title ---

    @Test
    void getTitle_allowedForProfile_returnsTitle()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisibleById(1L, 12))
                .thenReturn(Optional.of(INCEPTION));

        assertThat(this.catalogueService.getTitleForProfile(
                ACCOUNT_ID, PROFILE_ID, 1L)).isEqualTo(INCEPTION);
    }

    @Test
    void getTitle_tooOldForProfile_throwsNotFound()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenReturn(TWELVE_PLUS_PROFILE);

        when(this.titleRepository.findVisibleById(3L, 12))
                .thenReturn(Optional.empty());

        assertThatThrownBy(() ->
                this.catalogueService.getTitleForProfile(ACCOUNT_ID, PROFILE_ID, 3L))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Title 3");
    }
}
