package com.example.demo.model;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class AgeCategoryTest
{
    @Test
    void testValidAgeCategory()
    {
        AgeCategory ageCategory = new AgeCategory(1, "12", 12);

        assertEquals(1L, ageCategory.getAgeCategoryId());
        assertEquals("12", ageCategory.getCategoryName());
        assertEquals(12, ageCategory.getMinimumAge());
    }

    @Test
    void testInvalidAgeCategoryId()
    {
        assertThrows(IllegalArgumentException.class, () -> new AgeCategory(0, "12", 12));
    }

    @Test
    void testInvalidMinimumAge()
    {
        assertThrows(IllegalArgumentException.class, () -> new AgeCategory(1, "10", 10));
    }
}