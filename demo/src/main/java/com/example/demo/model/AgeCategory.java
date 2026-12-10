package com.example.demo.model;

public class AgeCategory
{
    private final long ageCategoryId;
    private final String categoryName;
    private final int minimumAge;

    public AgeCategory(long ageCategoryId, String categoryName, int minimumAge)
    {
        if (ageCategoryId <= 0)
        {
            throw new IllegalArgumentException("AgeCategory ID must be greater than zero.");
        }

        if (categoryName == null || categoryName.isBlank())
        {
            throw new IllegalArgumentException("category name cannot be empty or null");
        }

        if (minimumAge != 0 &&
            minimumAge != 6 &&
            minimumAge != 9 &&
            minimumAge != 12 &&
            minimumAge != 14 &&
            minimumAge != 16 &&
            minimumAge != 18)
        {
            throw new IllegalArgumentException("Invalid minimum age");
        }

        String expectedCategoryName;

        if (minimumAge == 0)
        {
            expectedCategoryName = "AL";
        }
        else
        {
            expectedCategoryName = String.valueOf(minimumAge);
        }

        if (!categoryName.equals(expectedCategoryName))
        {
            throw new IllegalArgumentException("Category name must match the minimum age");
        }

        this.ageCategoryId = ageCategoryId;
        this.categoryName = categoryName;
        this.minimumAge = minimumAge;
    }

    public long getAgeCategoryId()
    {
        return ageCategoryId;
    }

    public String getCategoryName()
    {
        return categoryName;
    }

    public int getMinimumAge()
    {
        return minimumAge;
    }
}

