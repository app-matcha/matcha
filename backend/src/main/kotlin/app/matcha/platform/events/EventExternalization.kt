package app.matcha.platform.events

import org.springframework.beans.factory.ObjectProvider
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.modulith.events.EventExternalizationConfiguration
import org.springframework.modulith.events.RoutingTarget
import tools.jackson.databind.json.JsonMapper

/** Sends every [DomainEvent] to the Kafka topic its [EventType] names, in its envelope. */
@Configuration(proxyBeanMethods = false)
class EventExternalization {
    /** Routes, keys and serializes each event for Spring Modulith. */
    @Bean
    fun externalizationConfiguration(mapperProvider: ObjectProvider<JsonMapper>): EventExternalizationConfiguration {
        val mapper by lazy { mapperProvider.getObject() }
        return EventExternalizationConfiguration
            .externalizing()
            .select { it is DomainEvent }
            .routeAll { event ->
                event as DomainEvent
                RoutingTarget.forTarget(EventEnvelope.typeOf(event).topic.address).andKey(event.messageKey())
            }.mapping { event -> mapper.writeValueAsString(EventEnvelope.wrap(event as DomainEvent, mapper)) }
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
