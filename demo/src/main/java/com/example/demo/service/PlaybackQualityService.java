package com.example.demo.service;

import com.example.demo.model.SubscriptionType;
import com.example.demo.model.VideoQuality;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.EnumSet;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;

/**
 * Decides in which qualities a title can be played, based on two things:
 * the qualities the title itself supports (technology and rights) and the account's subscription.
 *
 * Example: a title available in SD and HD, watched on a UHD subscription, plays in SD or HD.
 * The same title on an SD subscription plays in SD only.
 */
@Service
public class PlaybackQualityService
{
    /**
     * @return the qualities this subscription may play this title in, lowest first (empty if none)
     */
    public Set<VideoQuality> playableQualities(SubscriptionType subscription, Set<VideoQuality> titleQualities)
    {
        Objects.requireNonNull(subscription, "subscription is required");
        Objects.requireNonNull(titleQualities, "titleQualities is required");

        EnumSet<VideoQuality> playable = EnumSet.noneOf(VideoQuality.class);
        for (VideoQuality quality : titleQualities)
        {
            if (subscription.allows(quality))
            {
                playable.add(quality);
            }
        }

        return Collections.unmodifiableSet(playable);
    }

    /**
     * @return the highest quality this subscription may play this title in, or empty if it cannot be played
     */
    public Optional<VideoQuality> bestPlayableQuality(SubscriptionType subscription, Set<VideoQuality> titleQualities)
    {
        return this.playableQualities(subscription, titleQualities).stream()
                .max(Enum::compareTo);
    }

    /**
     * @return true if the title supports the requested quality and the subscription allows it
     */
    public boolean canPlay(SubscriptionType subscription, Set<VideoQuality> titleQualities, VideoQuality requested)
    {
        Objects.requireNonNull(requested, "requested quality is required");

        return this.playableQualities(subscription, titleQualities).contains(requested);
    }
}
