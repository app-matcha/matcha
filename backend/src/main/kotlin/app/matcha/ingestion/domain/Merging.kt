package app.matcha.ingestion.domain

object Merging {
    fun merge(places: List<SourcePlace>): SourcePlace {
        require(places.isNotEmpty())
        if (places.size == 1) return places.single()
        val ordered =
            places.sortedWith(
                compareByDescending<SourcePlace, java.time.Instant?>(nullsFirst()) { it.scrapedAt }.thenByDescending { completeness(it) },
            )
        val first = ordered.first()
        return first.copy(
            address = ordered.firstNotNullOfOrNull { it.address },
            phone = ordered.firstNotNullOfOrNull { it.phone },
            website = ordered.firstNotNullOfOrNull { it.website },
            countryCode = ordered.firstNotNullOfOrNull { it.countryCode },
            priceLevel = ordered.firstNotNullOfOrNull { it.priceLevel },
            rating = ordered.firstNotNullOfOrNull { it.rating },
            reviewCount = ordered.firstNotNullOfOrNull { it.reviewCount },
            hours = ordered.firstNotNullOfOrNull { it.hours },
            tagSlugs = ordered.flatMap { it.tagSlugs }.distinct().sorted(),
            permanentlyClosed = ordered.firstNotNullOfOrNull { it.permanentlyClosed },
        )
    }

    private fun completeness(place: SourcePlace) =
        listOf(
            place.address,
            place.phone,
            place.website,
            place.priceLevel,
            place.rating,
            place.reviewCount,
            place.hours,
        ).count { it != null }
}
