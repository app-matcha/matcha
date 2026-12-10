package app.matcha.support

import org.springframework.boot.test.context.TestConfiguration
import org.springframework.boot.testcontainers.service.connection.ServiceConnection
import org.springframework.context.annotation.Bean
import org.testcontainers.kafka.KafkaContainer
import org.testcontainers.postgresql.PostgreSQLContainer
import org.testcontainers.utility.DockerImageName

@TestConfiguration(proxyBeanMethods = false)
class TestcontainersConfiguration {
    @Bean
    @ServiceConnection
    fun postgres() =
        PostgreSQLContainer(
            DockerImageName.parse("postgis/postgis:17-3.6").asCompatibleSubstituteFor("postgres"),
        )

    @Bean
    @ServiceConnection
    fun kafka() = KafkaContainer(DockerImageName.parse("apache/kafka:4.3.2"))
}
