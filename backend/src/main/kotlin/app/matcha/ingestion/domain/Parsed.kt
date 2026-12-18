package app.matcha.ingestion.domain

sealed interface Parsed {
    data class Place(
        val place: SourcePlace,
    ) : Parsed

    data class Rejected(
        val reason: String,
    ) : Parsed
}
