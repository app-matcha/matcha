package app.matcha.support

import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc
import org.springframework.context.annotation.Import

@Target(AnnotationTarget.CLASS)
@Retention(AnnotationRetention.RUNTIME)
@SpringBootTest(properties = ["matcha.supabase.url=${TestTokens.SUPABASE_URL}"])
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration::class, TestTokens.Decoder::class)
annotation class IntegrationTest
