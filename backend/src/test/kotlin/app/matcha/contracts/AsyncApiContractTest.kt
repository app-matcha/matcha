package app.matcha.contracts

import app.matcha.platform.events.DomainEvent
import app.matcha.platform.events.EventType
import app.matcha.platform.events.Topic
import app.matcha.support.Contracts
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.context.annotation.ClassPathScanningCandidateComponentProvider
import org.springframework.core.type.filter.AnnotationTypeFilter

/** Keeps published events in step with `contracts/asyncapi.yaml` (constitution principles II and IV). */
class AsyncApiContractTest {
    private val channels = Contracts.asyncApi["channels"]

    @Test
    fun `topics are the contract's channels`() {
        val addresses = channels.properties().map { it.value["address"].asText() }
        assertThat(Topic.entries.map { it.address }).containsExactlyInAnyOrderElementsOf(addresses)
    }

    @Test
    fun `every event the app publishes is in the contract, on its topic`() {
        val scanner =
            ClassPathScanningCandidateComponentProvider(
                false,
            ).apply { addIncludeFilter(AnnotationTypeFilter(EventType::class.java)) }
        scanner
            .findCandidateComponents("app.matcha")
            .map { Class.forName(it.beanClassName) }
            .filterNot { it.getAnnotation(EventType::class.java).name.startsWith("test.") }
            .forEach { type ->
                assertThat(DomainEvent::class.java.isAssignableFrom(type)).describedAs("$type implements DomainEvent").isTrue
                val annotation = type.getAnnotation(EventType::class.java)
                val channel =
                    channels.properties().firstOrNull { it.value["address"].asText() == annotation.topic.address }?.value
                        ?: error("No channel for ${annotation.topic}")
                val names =
                    channel["messages"].properties().map { (_, ref) ->
                        val message = ref["\$ref"].asText().substringAfterLast('/')
                        Contracts.asyncApi["components"]["messages"][message]["name"].asText()
                    }
                assertThat(names).describedAs("messages on ${annotation.topic.address}").contains(annotation.name)
            }
    }
}
