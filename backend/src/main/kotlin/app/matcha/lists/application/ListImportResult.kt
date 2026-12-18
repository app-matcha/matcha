package app.matcha.lists.application

data class ListImportResult(
    val slug: String,
    /** The status the list was saved with, or null when the file could not be read. */
    val status: String?,
    val issues: List<String>,
)
