package app.matcha.catalog.domain

import java.text.Normalizer

object Slugs {
    fun of(text: String): String =
        Normalizer
            .normalize(text, Normalizer.Form.NFKD)
            .replace(Regex("\\p{M}+"), "")
            .lowercase()
            .replace(Regex("[^a-z0-9]+"), "-")
            .trim('-')
            .take(60)
            .trimEnd('-')
            .ifEmpty { "restaurant" }
}
