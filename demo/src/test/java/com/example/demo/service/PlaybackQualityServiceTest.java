package com.example.demo.service;

import com.example.demo.model.SubscriptionType;
import com.example.demo.model.VideoQuality;
import org.junit.jupiter.api.Test;

import java.util.EnumSet;
import java.util.Set;

import static com.example.demo.model.VideoQuality.HD;
import static com.example.demo.model.VideoQuality.SD;
import static com.example.demo.model.VideoQuality.UHD;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PlaybackQualityServiceTest
{
    private static final Set<VideoQuality> ALL_QUALITIES = EnumSet.allOf(VideoQuality.class);

    private final PlaybackQualityService service = new PlaybackQualityService();

    // --- playableQualities ---

    @Test
    void sdSubscription_onlyPlaysSd()
    {
        assertThat(this.service.playableQualities(SubscriptionType.SD, ALL_QUALITIES)).containsExactly(SD);
    }

    @Test
    void hdSubscription_playsSdAndHd()
    {
        assertThat(this.service.playableQualities(SubscriptionType.HD, ALL_QUALITIES)).containsExactly(SD, HD);
    }

    @Test
    void uhdSubscription_playsEveryQuality()
    {
        assertThat(this.service.playableQualities(SubscriptionType.UHD, ALL_QUALITIES)).containsExactly(SD, HD, UHD);
    }

    @Test
    void uhdSubscription_isLimitedToWhatTheTitleSupports()
    {
        assertThat(this.service.playableQualities(SubscriptionType.UHD, EnumSet.of(SD, HD))).containsExactly(SD, HD);
    }

    @Test
    void sdSubscription_cannotPlayTitleWithoutSd()
    {
        assertThat(this.service.playableQualities(SubscriptionType.SD, EnumSet.of(HD, UHD))).isEmpty();
    }

    @Test
    void titleWithoutQualities_cannotBePlayed()
    {
        assertThat(this.service.playableQualities(SubscriptionType.UHD, EnumSet.noneOf(VideoQuality.class))).isEmpty();
    }

    @Test
    void playableQualities_cannotBeChangedByCaller()
    {
        Set<VideoQuality> result = this.service.playableQualities(SubscriptionType.HD, ALL_QUALITIES);

        assertThatThrownBy(() -> result.add(UHD)).isInstanceOf(UnsupportedOperationException.class);
    }

    @Test
    void playableQualities_missingInput_throws()
    {
        assertThatThrownBy(() -> this.service.playableQualities(null, ALL_QUALITIES))
                .isInstanceOf(NullPointerException.class);
        assertThatThrownBy(() -> this.service.playableQualities(SubscriptionType.HD, null))
                .isInstanceOf(NullPointerException.class);
    }

    // --- bestPlayableQuality ---

    @Test
    void bestQuality_isHighestAllowed()
    {
        assertThat(this.service.bestPlayableQuality(SubscriptionType.HD, ALL_QUALITIES)).contains(HD);
        assertThat(this.service.bestPlayableQuality(SubscriptionType.UHD, EnumSet.of(SD, HD))).contains(HD);
    }

    @Test
    void bestQuality_isEmptyWhenNothingCanBePlayed()
    {
        assertThat(this.service.bestPlayableQuality(SubscriptionType.SD, EnumSet.of(UHD))).isEmpty();
    }

    // --- canPlay ---

    @Test
    void canPlay_allowedAndSupported_isTrue()
    {
        assertThat(this.service.canPlay(SubscriptionType.HD, ALL_QUALITIES, HD)).isTrue();
    }

    @Test
    void canPlay_aboveSubscription_isFalse()
    {
        assertThat(this.service.canPlay(SubscriptionType.HD, ALL_QUALITIES, UHD)).isFalse();
    }

    @Test
    void canPlay_notSupportedByTitle_isFalse()
    {
        assertThat(this.service.canPlay(SubscriptionType.UHD, EnumSet.of(SD), HD)).isFalse();
    }

    @Test
    void canPlay_missingRequestedQuality_throws()
    {
        assertThatThrownBy(() -> this.service.canPlay(SubscriptionType.HD, ALL_QUALITIES, null))
                .isInstanceOf(NullPointerException.class);
    }
}
