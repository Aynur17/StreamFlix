package com.example.demo.model;

import com.example.demo.exception.InvalidInputException;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class VideoQualityTest
{
    @Test
    void qualitiesAreOrderedFromLowestToHighest()
    {
        assertThat(VideoQuality.SD.isAtMost(VideoQuality.HD)).isTrue();
        assertThat(VideoQuality.HD.isAtMost(VideoQuality.UHD)).isTrue();
        assertThat(VideoQuality.UHD.isAtMost(VideoQuality.SD)).isFalse();
        assertThat(VideoQuality.HD.isAtMost(VideoQuality.HD)).isTrue();
    }

    @Test
    void fromString_ignoresCaseAndSpaces()
    {
        assertThat(VideoQuality.fromString(" sd")).isEqualTo(VideoQuality.SD);
        assertThat(VideoQuality.fromString("uhd ")).isEqualTo(VideoQuality.UHD);
    }

    @Test
    void fromString_unknownValue_throwsInvalidInput()
    {
        assertThatThrownBy(() -> VideoQuality.fromString("8K"))
                .isInstanceOfSatisfying(InvalidInputException.class, exception ->
                        assertThat(exception.getFieldErrors()).containsOnlyKeys("quality"));
    }

    @Test
    void fromString_blank_throwsInvalidInput()
    {
        assertThatThrownBy(() -> VideoQuality.fromString("  "))
                .isInstanceOf(InvalidInputException.class);
    }
}
