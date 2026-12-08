package com.example.demo.dto;

import java.util.List;
import java.util.function.Function;

/**
 * One page of a collection, with the information a client needs to fetch the other pages.
 * Reusable for every paginated list (titles, viewing history, payments, ...).
 */
public record PageResponse<T>(
        List<T> items,
        int page,
        int size,
        long totalItems,
        int totalPages
)
{
    public static <T> PageResponse<T> of(List<T> items, int page, int size, long totalItems)
    {
        int totalPages = (int) ((totalItems + size - 1) / size);

        return new PageResponse<>(items, page, size, totalItems, totalPages);
    }

    public <R> PageResponse<R> map(Function<T, R> mapper)
    {
        return new PageResponse<>(this.items.stream().map(mapper).toList(), this.page, this.size, this.totalItems, this.totalPages);
    }
}
