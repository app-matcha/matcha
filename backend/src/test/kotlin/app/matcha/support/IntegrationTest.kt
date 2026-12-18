package app.matcha.support

import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import

@Target(AnnotationTarget.CLASS)
@Retention(AnnotationRetention.RUNTIME)
@SpringBootTest(
    properties = [
        "matcha.supabase.url=${TestTokens.SUPABASE_URL}",
        "matcha.supabase.service-role-key=sb_secret_integration_tests",
        "matcha.supabase.anon-key=test-anon-key",
        "matcha.admin.emails=${TestTokens.ADMIN_EMAIL}, other-admin@matcha.test",
        "matcha.admin.origins=https://admin.matcha.test",
        "spring.testcontainers.beans.startup=parallel",
        "spring.kafka.producer.properties.max.block.ms=2000",
        "spring.kafka.producer.properties.request.timeout.ms=2000",
        "spring.kafka.producer.properties.delivery.timeout.ms=4000",
    ],
)
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration::class, TestTokens.Decoder::class, RecordingPhotoStore::class, RecordingAuthAccounts::class)
annotation class IntegrationTest
