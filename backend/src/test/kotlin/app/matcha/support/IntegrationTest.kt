package app.matcha.support

import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import

/** A full application against real Postgres and Kafka. Contexts are cached, so the containers start once per run. */
@Target(AnnotationTarget.CLASS)
@Retention(AnnotationRetention.RUNTIME)
@SpringBootTest(properties = ["matcha.supabase.url=${TestTokens.SUPABASE_URL}"])
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration::class, TestTokens.Decoder::class)
annotation class IntegrationTest
