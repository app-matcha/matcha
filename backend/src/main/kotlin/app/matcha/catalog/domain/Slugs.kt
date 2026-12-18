package app.matcha.catalog.domain

import java.text.Normalizer

object Slugs {
    private const val MAX_LENGTH = 60

    fun slugify(text: String): String =
        Normalizer
            .normalize(text, Normalizer.Form.NFKD)
            .replace(Regex("""\p{M}+"""), "")
            .lowercase()
            .replace(Regex("[^a-z0-9]+"), "-")
            .trim('-')
            .take(MAX_LENGTH)
            .trimEnd('-')
            .ifEmpty { "restaurant" }
}
