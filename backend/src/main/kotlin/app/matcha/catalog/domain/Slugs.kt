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

    /** The slug of [name], with -2, -3 and so on added until it is not [taken]. */
    fun unique(
        name: String,
        taken: (String) -> Boolean,
    ): String {
        val base = slugify(name)
        return generateSequence(1) { it + 1 }
            .map { if (it == 1) base else "$base-$it" }
            .first { !taken(it) }
    }
}
