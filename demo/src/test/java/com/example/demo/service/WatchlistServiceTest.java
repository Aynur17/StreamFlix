package com.example.demo.service;

import com.example.demo.exception.ConflictException;
import com.example.demo.exception.ResourceNotFoundException;
import com.example.demo.model.Profile;
import com.example.demo.model.Title;
import com.example.demo.repository.WatchlistRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DuplicateKeyException;

import java.time.LocalDate;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class WatchlistServiceTest
{
    private static final long ACCOUNT_ID = 1L;
    private static final long PROFILE_ID = 5L;
    private static final long TITLE_ID = 7L;
    private static final Profile TWELVE_PLUS_PROFILE = new Profile(PROFILE_ID, ACCOUNT_ID, "Kids", 4L, "12", 12, null);
    private static final Title INCEPTION =
            new Title(TITLE_ID, "Inception", null, LocalDate.of(2010, 7, 16), "FILM", "12", 12);
    private static final Title FROZEN =
            new Title(2L, "Frozen", null, LocalDate.of(2013, 11, 27), "FILM", "AL", 0);

    @Mock
    private ProfileService profileService;

    @Mock
    private CatalogueService catalogueService;

    @Mock
    private WatchlistRepository watchlistRepository;

    @InjectMocks
    private WatchlistService watchlistService;

    // --- Reading ---

    @Test
    void getWatchlist_existingProfile_returnsTitlesWithinProfileAge()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID)).thenReturn(TWELVE_PLUS_PROFILE);
        when(this.watchlistRepository.findTitlesByProfileId(PROFILE_ID, 12)).thenReturn(List.of(INCEPTION, FROZEN));

        List<Title> result = this.watchlistService.getWatchlist(ACCOUNT_ID, PROFILE_ID);

        assertThat(result).containsExactly(INCEPTION, FROZEN);
    }

    @Test
    void getWatchlist_emptyWatchlist_returnsEmptyList()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID)).thenReturn(TWELVE_PLUS_PROFILE);
        when(this.watchlistRepository.findTitlesByProfileId(PROFILE_ID, 12)).thenReturn(List.of());

        assertThat(this.watchlistService.getWatchlist(ACCOUNT_ID, PROFILE_ID)).isEmpty();
    }

    @Test
    void getWatchlist_profileOfOtherAccount_throwsNotFound()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenThrow(new ResourceNotFoundException("Profile 5 does not exist in account 1."));

        assertThatThrownBy(() -> this.watchlistService.getWatchlist(ACCOUNT_ID, PROFILE_ID))
                .isInstanceOf(ResourceNotFoundException.class);
        verifyNoInteractions(this.watchlistRepository);
    }

    // --- Adding ---

    @Test
    void addTitle_newAllowedTitle_addsToWatchlist()
    {
        when(this.catalogueService.getTitleForProfile(ACCOUNT_ID, PROFILE_ID, TITLE_ID)).thenReturn(INCEPTION);
        when(this.watchlistRepository.isOnWatchlist(PROFILE_ID, TITLE_ID)).thenReturn(false);

        this.watchlistService.addTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID);

        verify(this.watchlistRepository).add(PROFILE_ID, TITLE_ID);
    }

    @Test
    void addTitle_titleMissingOrAboveProfileAge_throwsNotFoundAndDoesNotAdd()
    {
        when(this.catalogueService.getTitleForProfile(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .thenThrow(new ResourceNotFoundException("Title 7 is not available for profile 5."));

        assertThatThrownBy(() -> this.watchlistService.addTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Title 7");
        verifyNoInteractions(this.watchlistRepository);
    }

    @Test
    void addTitle_profileOfOtherAccount_throwsNotFoundAndDoesNotAdd()
    {
        when(this.catalogueService.getTitleForProfile(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .thenThrow(new ResourceNotFoundException("Profile 5 does not exist in account 1."));

        assertThatThrownBy(() -> this.watchlistService.addTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Profile 5");
        verifyNoInteractions(this.watchlistRepository);
    }

    @Test
    void addTitle_titleAlreadyOnWatchlist_throwsConflict()
    {
        when(this.catalogueService.getTitleForProfile(ACCOUNT_ID, PROFILE_ID, TITLE_ID)).thenReturn(INCEPTION);
        when(this.watchlistRepository.isOnWatchlist(PROFILE_ID, TITLE_ID)).thenReturn(true);

        assertThatThrownBy(() -> this.watchlistService.addTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .isInstanceOf(ConflictException.class)
                .hasMessageContaining("already on the watchlist");
        verify(this.watchlistRepository, never()).add(anyLong(), anyLong());
    }

    @Test
    void addTitle_duplicateInsertedConcurrently_throwsConflict()
    {
        when(this.catalogueService.getTitleForProfile(ACCOUNT_ID, PROFILE_ID, TITLE_ID)).thenReturn(INCEPTION);
        when(this.watchlistRepository.isOnWatchlist(PROFILE_ID, TITLE_ID)).thenReturn(false);
        doThrow(new DuplicateKeyException("unique violation"))
                .when(this.watchlistRepository).add(PROFILE_ID, TITLE_ID);

        assertThatThrownBy(() -> this.watchlistService.addTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .isInstanceOf(ConflictException.class);
    }

    // --- Removing ---

    @Test
    void removeTitle_titleOnWatchlist_removesIt()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID)).thenReturn(TWELVE_PLUS_PROFILE);
        when(this.watchlistRepository.remove(PROFILE_ID, TITLE_ID)).thenReturn(true);

        this.watchlistService.removeTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID);

        verify(this.watchlistRepository).remove(PROFILE_ID, TITLE_ID);
    }

    @Test
    void removeTitle_titleNotOnWatchlist_throwsNotFound()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID)).thenReturn(TWELVE_PLUS_PROFILE);
        when(this.watchlistRepository.remove(PROFILE_ID, TITLE_ID)).thenReturn(false);

        assertThatThrownBy(() -> this.watchlistService.removeTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("not on the watchlist");
    }

    @Test
    void removeTitle_profileOfOtherAccount_throwsNotFoundAndDoesNotRemove()
    {
        when(this.profileService.getProfile(ACCOUNT_ID, PROFILE_ID))
                .thenThrow(new ResourceNotFoundException("Profile 5 does not exist in account 1."));

        assertThatThrownBy(() -> this.watchlistService.removeTitle(ACCOUNT_ID, PROFILE_ID, TITLE_ID))
                .isInstanceOf(ResourceNotFoundException.class);
        verifyNoInteractions(this.watchlistRepository);
    }
}
