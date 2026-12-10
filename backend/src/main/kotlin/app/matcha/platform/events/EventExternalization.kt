package app.matcha.platform.events

import org.springframework.beans.factory.ObjectProvider
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.modulith.events.EventExternalizationConfiguration
import org.springframework.modulith.events.RoutingTarget
import tools.jackson.databind.json.JsonMapper

/**
 * Sends every [DomainEvent] from the outbox to its module's topic, wrapped in
 * the shared envelope and serialised as JSON with the app's snake_case mapper.
 */
@Configuration(proxyBeanMethods = false)
class EventExternalization {
    // Spring creates this bean very early, before configuration properties can be
    // bound, so the mapper is looked up lazily when the first event is sent.
    @Bean
    fun eventExternalizationConfiguration(mapperProvider: ObjectProvider<JsonMapper>): EventExternalizationConfiguration {
        val mapper by lazy { mapperProvider.getObject() }
        return EventExternalizationConfiguration
            .externalizing()
            .select { it is DomainEvent }
            .routeAll { event ->
                event as DomainEvent
                RoutingTarget.forTarget(EventEnvelope.typeOf(event).topic.address).andKey(event.messageKey())
            }.mapping { event -> mapper.writeValueAsString(EventEnvelope.of(event as DomainEvent, mapper)) }
            // Headers are computed from the mapped (serialised) envelope.
            .headers { json ->
                val envelope = mapper.readTree(json as String)
                mapOf(
                    "event_type" to envelope["type"].asString(),
                    "event_version" to envelope["version"].asString(),
                    "content-type" to "application/json",
                )
            }.build()
    }
}
