package app.matcha.catalog.application

import app.matcha.catalog.domain.RestaurantRepository
import org.slf4j.LoggerFactory
import org.springframework.scheduling.annotation.Scheduled
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class FreshnessCheck(
    private val restaurants: RestaurantRepository,
    private val window: ReviewWindow,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    @Scheduled(cron = "\${matcha.catalog.freshness-cron:0 41 4 * * *}")
    @Transactional
    fun flagUnverified(): Int {
        val flagged = restaurants.flagUnverifiedSince(window.staleBefore())
        if (flagged > 0) log.info("Flagged {} restaurants for review: not verified in {}", flagged, window.reviewAfter)
        return flagged
    }
}
