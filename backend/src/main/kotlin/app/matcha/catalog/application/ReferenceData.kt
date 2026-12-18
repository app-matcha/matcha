package app.matcha.catalog.application

import app.matcha.catalog.domain.AreaRepository
import app.matcha.catalog.domain.AreaSource
import org.slf4j.LoggerFactory
import org.springframework.boot.context.event.ApplicationStartedEvent
import org.springframework.context.event.EventListener
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional

@Service
class ReferenceData(
    private val source: AreaSource,
    private val geography: AreaRepository,
) {
    private val log = LoggerFactory.getLogger(javaClass)

    @EventListener(ApplicationStartedEvent::class)
    @Transactional
    fun syncAreas() {
        var changed = 0
        source.load().forEach { (city, areas) ->
            geography.upsertCity(city)
            areas.forEach { if (geography.upsertArea(it)) changed++ }
        }
        val assigned = geography.assignMissingAreas()
        if (changed > 0 || assigned > 0) log.info("Areas: {} added or changed, {} restaurants assigned", changed, assigned)
    }
}
