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
    private const val NOT_A_TIME = "must be a date such as 2026-12-31 or an instant such as 2026-12-31T18:00:00Z"

    fun read(text: String): ListFile {
        val root = yaml.readTree(text)
        val checked = root.text("checked")?.let(::date)
        val startsAt = root.text("starts_at")?.let { instant(it, endOfDay = false) }
        val endsAt = root.text("ends_at")?.let { instant(it, endOfDay = true) }
        val unreadable =
            buildList {
                if (root.text("checked") != null && checked == null) add("checked must be a date such as 2026-12-31")
                if (root.text("starts_at") != null && startsAt == null) add("starts_at $NOT_A_TIME")
                if (root.text("ends_at") != null && endsAt == null) add("ends_at $NOT_A_TIME")
            }
        return ListFile(
            slug = root.text("slug"),
            city = root.text("city"),
            kind = root.text("kind"),
            status = root.text("status"),
            checked = checked,
            title = root.text("title"),
            lede = root.text("lede"),
            closing = root.text("closing"),
            cover = root.text("cover"),
            startsAt = startsAt,
            endsAt = endsAt,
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
            unreadable = unreadable,
        )
    }

    private fun JsonNode.items(): List<JsonNode> = (0 until size()).map { get(it) }

    private fun JsonNode.text(field: String): String? =
        get(field)
            ?.takeIf { !it.isNull }
            ?.asString()
            ?.trim()
            ?.takeIf { it.isNotEmpty() }

    private fun date(text: String): LocalDate? = runCatching { LocalDate.parse(text) }.getOrNull()

    /** A date means the whole day in Lisbon: starts_at at its first minute, ends_at after its last. */
    fun instant(
        text: String,
        endOfDay: Boolean,
    ): Instant? =
        runCatching { Instant.parse(text) }.getOrNull()
            ?: date(text)
                ?.let { if (endOfDay) it.plusDays(1) else it }
                ?.atStartOfDay(LISBON)
                ?.toInstant()
}
