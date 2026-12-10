package app.matcha.catalog.application

import org.springframework.boot.context.properties.ConfigurationProperties
import java.time.Duration

@ConfigurationProperties("matcha.catalog")
data class CatalogProperties(
    val reviewAfter: Duration = Duration.ofDays(30),
)
