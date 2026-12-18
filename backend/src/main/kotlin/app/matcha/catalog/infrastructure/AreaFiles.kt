package app.matcha.catalog.infrastructure

import org.springframework.boot.context.properties.ConfigurationProperties

@ConfigurationProperties("matcha.catalog.areas")
data class AreaFiles(
    val files: List<String> = listOf("classpath:catalog/areas-lisbon.geojson"),
)
