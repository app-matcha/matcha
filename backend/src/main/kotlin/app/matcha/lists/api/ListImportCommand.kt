package app.matcha.lists.api

import app.matcha.lists.application.ListImport
import org.slf4j.LoggerFactory
import org.springframework.boot.ApplicationArguments
import org.springframework.boot.ApplicationRunner
import org.springframework.boot.SpringApplication
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty
import org.springframework.context.ApplicationContext
import org.springframework.stereotype.Component
import java.nio.file.Files
import java.nio.file.Path
import kotlin.io.path.extension
import kotlin.io.path.isDirectory
import kotlin.io.path.name
import kotlin.system.exitProcess

/**
 * Loads the list files from the dataset repo: `--matcha.lists.import=<folder or file>`.
 * Each list is saved as a draft, or set live when its file says `status: live` and nothing blocks it.
 */
@Component
@ConditionalOnProperty("matcha.lists.import")
class ListImportCommand(
    private val import: ListImport,
    private val context: ApplicationContext,
) : ApplicationRunner {
    private val log = LoggerFactory.getLogger(javaClass)

    override fun run(args: ApplicationArguments) {
        val path = Path.of(context.environment.getRequiredProperty("matcha.lists.import"))
        val results = import.run(files(path).map { ListYaml.read(Files.readString(it)) })
        results.forEach { result ->
            when {
                result.status == null -> log.warn("List {} was not imported: {}", result.slug, result.issues.joinToString("; "))
                result.issues.isEmpty() -> log.info("List {} is {}", result.slug, result.status)
                else -> log.info("List {} is {}, to fix:\n  {}", result.slug, result.status, result.issues.joinToString("\n  "))
            }
        }
        log.info(
            "Lists from {}: {} read, {} live, {} draft, {} archived, {} not imported",
            path.fileName,
            results.size,
            results.count { it.status == "live" },
            results.count { it.status == "draft" },
            results.count { it.status == "archived" },
            results.count { it.status == null },
        )
        if (context.environment.getProperty("matcha.lists.exit", Boolean::class.java, true)) {
            exitProcess(SpringApplication.exit(context))
        }
    }

    private fun files(path: Path): List<Path> =
        if (path.isDirectory()) {
            Files.list(path).use { paths ->
                paths.filter { it.extension == "yaml" || it.extension == "yml" }.sorted(compareBy { it.name }).toList()
            }
        } else {
            listOf(path)
        }
}
