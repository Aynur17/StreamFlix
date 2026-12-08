package com.example.demo.model;

import com.example.demo.exception.InvalidInputException;

import java.util.Locale;
import java.util.Map;

/**
 * The three StreamFlix subscriptions. Each one sets the highest quality a title may be played in.
 * Monthly prices are not stored here: they are data and will come from the database.
 */
public enum SubscriptionType
{
    SD(VideoQuality.SD),
    HD(VideoQuality.HD),
    UHD(VideoQuality.UHD);

    private final VideoQuality highestQuality;

    SubscriptionType(VideoQuality highestQuality)
    {
        this.highestQuality = highestQuality;
    }

    public VideoQuality getHighestQuality()
    {
        return this.highestQuality;
    }

    /**
     * SD allows SD; HD allows SD and HD; UHD allows all three.
     */
    public boolean allows(VideoQuality quality)
    {
        return quality.isAtMost(this.highestQuality);
    }

    /**
     * Parses a subscription type from API input or the database, ignoring case and surrounding spaces.
     *
     * @throws InvalidInputException if the value is not SD, HD or UHD
     */
    public static SubscriptionType fromString(String value)
    {
        if (value != null)
        {
            String normalised = value.trim().toUpperCase(Locale.ROOT);
            for (SubscriptionType type : values())
            {
                if (type.name().equals(normalised))
                {
                    return type;
                }
            }
        }
        throw new InvalidInputException(Map.of("subscriptionType", "Subscription type must be SD, HD or UHD."));
    }
}
