package com.example.demo.model;

import com.example.demo.exception.InvalidInputException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class SubscriptionTypeTest
{
    @ParameterizedTest(name = "{0} subscription allows {1}: {2}")
    @CsvSource({
            "SD,  SD,  true",
            "SD,  HD,  false",
            "SD,  UHD, false",
            "HD,  SD,  true",
            "HD,  HD,  true",
            "HD,  UHD, false",
            "UHD, SD,  true",
            "UHD, HD,  true",
            "UHD, UHD, true"
    })
    void allows_followsTheUseCaseRules(SubscriptionType subscription, VideoQuality quality, boolean expected)
    {
        assertThat(subscription.allows(quality)).isEqualTo(expected);
    }

    @Test
    void highestQuality_matchesSubscriptionName()
    {
        assertThat(SubscriptionType.SD.getHighestQuality()).isEqualTo(VideoQuality.SD);
        assertThat(SubscriptionType.HD.getHighestQuality()).isEqualTo(VideoQuality.HD);
        assertThat(SubscriptionType.UHD.getHighestQuality()).isEqualTo(VideoQuality.UHD);
    }

    @Test
    void fromString_ignoresCaseAndSpaces()
    {
        assertThat(SubscriptionType.fromString(" hd ")).isEqualTo(SubscriptionType.HD);
        assertThat(SubscriptionType.fromString("Uhd")).isEqualTo(SubscriptionType.UHD);
    }

    @Test
    void fromString_unknownValue_throwsInvalidInput()
    {
        assertThatThrownBy(() -> SubscriptionType.fromString("4K"))
                .isInstanceOfSatisfying(InvalidInputException.class, exception ->
                        assertThat(exception.getFieldErrors()).containsOnlyKeys("subscriptionType"));
    }

    @Test
    void fromString_null_throwsInvalidInput()
    {
        assertThatThrownBy(() -> SubscriptionType.fromString(null))
                .isInstanceOf(InvalidInputException.class);
    }
}
