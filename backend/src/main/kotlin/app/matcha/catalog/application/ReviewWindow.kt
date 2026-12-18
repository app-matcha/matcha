package app.matcha.catalog.application

import org.springframework.stereotype.Component
import java.time.Clock
import java.time.Duration
import java.time.Instant

/** How long a place stays trusted after its source last confirmed it, before a curator has to look again. */
@Component
class ReviewWindow(
    private val properties: CatalogProperties,
    private val clock: Clock,
) {
    val reviewAfter: Duration get() = properties.reviewAfter

    /** Places not verified since this moment are due for review. */
    fun staleBefore(): Instant = clock.instant() - properties.reviewAfter
}
