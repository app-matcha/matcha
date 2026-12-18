package app.matcha.ingestion.domain

import java.time.Instant

object Merging {
    fun merge(places: List<SourcePlace>): SourcePlace {
        require(places.isNotEmpty())
        if (places.size == 1) return places.single()
        val ordered = places.sortedWith(compareByDescending<SourcePlace, Instant?>(nullsFirst()) { it.scrapedAt })
        return ordered.first().copy(
            countryCode = ordered.firstNotNullOfOrNull { it.countryCode },
            tagSlugs = ordered.flatMapTo(sortedSetOf()) { it.tagSlugs }.toList(),
            isPermanentlyClosed = ordered.firstNotNullOfOrNull { it.isPermanentlyClosed },
            isTemporarilyClosed = ordered.firstNotNullOfOrNull { it.isTemporarilyClosed },
        )
    }
}
