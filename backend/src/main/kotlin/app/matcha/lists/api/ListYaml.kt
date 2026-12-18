package app.matcha.lists.api

import app.matcha.lists.application.ListFile
import app.matcha.lists.application.ListFilePlace
import tools.jackson.databind.JsonNode
import tools.jackson.dataformat.yaml.YAMLMapper
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

/** Reads a list file from the dataset repo, such as lists/old-school-lisbon.yaml. */
object ListYaml {
    private val yaml = YAMLMapper.builder().build()
    private val LISBON: ZoneId = ZoneId.of("Europe/Lisbon")

    fun read(text: String): ListFile {
        val root = yaml.readTree(text)
        return ListFile(
            slug = root.text("slug"),
            city = root.text("city"),
            kind = root.text("kind"),
            status = root.text("status"),
            checked = root.text("checked")?.let { runCatching { LocalDate.parse(it) }.getOrNull() },
            title = root.text("title"),
            lede = root.text("lede"),
            closing = root.text("closing"),
            cover = root.text("cover"),
            startsAt = root.text("starts_at")?.let { instant(it, endOfDay = false) },
            endsAt = root.text("ends_at")?.let { instant(it, endOfDay = true) },
            badge = root.text("badge"),
            featured = root["featured"]?.asBoolean() ?: false,
            position = root["position"]?.asInt() ?: 0,
            places =
                root["places"]?.items()?.map { place ->
                    ListFilePlace(
                        restaurant = place.text("restaurant"),
                        placeId = place.text("place_id"),
                        name = place.text("name"),
                        tag = place.text("tag"),
                        layout = place.text("layout"),
                        blurb = place.text("blurb"),
                        order = place.text("order"),
                        photos = place["photos"]?.items()?.map { it.asInt() }.orEmpty(),
                    )
                } ?: emptyList(),
        )
    }

    private fun JsonNode.items(): List<JsonNode> = (0 until size()).map { get(it) }

    private fun JsonNode.text(field: String): String? =
        get(field)
            ?.takeIf { !it.isNull }
            ?.asString()
            ?.trim()
            ?.takeIf { it.isNotEmpty() }

    // NOTE: A date means the whole day in Lisbon: starts_at at its first minute, ends_at after its last.
    private fun instant(
        text: String,
        endOfDay: Boolean,
    ): Instant? =
        runCatching { Instant.parse(text) }.getOrNull()
            ?: runCatching { LocalDate.parse(text) }
                .getOrNull()
                ?.let { if (endOfDay) it.plusDays(1) else it }
                ?.atStartOfDay(LISBON)
                ?.toInstant()
}
