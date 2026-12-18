package app.matcha.lists.application

import org.springframework.boot.context.properties.ConfigurationProperties
import java.nio.file.Path

@ConfigurationProperties("matcha.lists")
data class ListsProperties(
    /** A list file, or a folder of them, to import, then exit. */
    val import: Path? = null,
)
