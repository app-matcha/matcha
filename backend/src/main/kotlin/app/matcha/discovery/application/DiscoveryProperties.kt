package app.matcha.discovery.application

import org.springframework.boot.context.properties.ConfigurationProperties

@ConfigurationProperties("matcha.discovery")
data class DiscoveryProperties(
    val matchThreshold: Int = 90,
)
