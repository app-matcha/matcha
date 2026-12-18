package app.matcha.catalog.domain

/** A place's opening hours and the time zone they are in, which is its city's. */
data class LocalHours(
    val hours: OpeningHours,
    val timezone: String?,
)
