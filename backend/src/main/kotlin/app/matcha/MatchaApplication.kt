package app.matcha

import app.matcha.platform.cli.OneOffCommand
import org.springframework.boot.SpringApplication
import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.context.properties.ConfigurationPropertiesScan
import org.springframework.boot.runApplication
import org.springframework.context.annotation.Bean
import org.springframework.scheduling.annotation.EnableScheduling
import java.time.Clock
import kotlin.system.exitProcess

/** The Matcha API: one Spring Boot app holding every module. */
@SpringBootApplication
@ConfigurationPropertiesScan
@EnableScheduling
class MatchaApplication {
    /** The clock every module reads the time from, so tests can fix it. */
    @Bean
    fun clock(): Clock = Clock.systemUTC()
}

/** Serves the API, or runs the one-off commands its arguments ask for and exits. */
fun main(args: Array<String>) {
    // NOTE: the context serves requests after main returns, so it must not be closed here.
    @Suppress("MissingUseCall")
    val context = runApplication<MatchaApplication>(args = args)
    if (context.getBeanNamesForType(OneOffCommand::class.java).isNotEmpty()) {
        exitProcess(SpringApplication.exit(context))
    }
}
