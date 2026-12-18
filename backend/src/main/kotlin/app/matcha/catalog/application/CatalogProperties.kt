package app.matcha.catalog.application

import org.springframework.boot.context.properties.ConfigurationProperties
import java.time.Duration

private const val DEFAULT_REVIEW_AFTER_DAYS = 30L

@ConfigurationProperties("matcha.catalog")
data class CatalogProperties(
    val reviewAfter: Duration = Duration.ofDays(DEFAULT_REVIEW_AFTER_DAYS),
)
