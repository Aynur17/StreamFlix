package com.example.demo.model;

import com.example.demo.exception.InvalidInputException;

import java.util.Locale;
import java.util.Map;

/**
 * Playback qualities, declared from lowest to highest.
 * The declaration order matters: it is used to compare qualities.
 */
public enum VideoQuality
{
    SD,
    HD,
    UHD;

    /**
     * Parses a quality from API input or the database, ignoring case and surrounding spaces.
     *
     * @throws InvalidInputException if the value is not SD, HD or UHD
     */
    public static VideoQuality fromString(String value)
    {
        if (value != null)
        {
            String normalised = value.trim().toUpperCase(Locale.ROOT);
            for (VideoQuality quality : values())
            {
                if (quality.name().equals(normalised))
                {
                    return quality;
                }
            }
        }
        throw new InvalidInputException(Map.of("quality", "Quality must be SD, HD or UHD."));
    }

    public boolean isAtMost(VideoQuality other)
    {
        return this.compareTo(other) <= 0;
    }
}
