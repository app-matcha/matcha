package app.matcha.ingestion

import java.util.UUID

object ScrapeRows {
    private val columns =
        listOf(
            "category",
            "title",
            "name",
            "placeId",
            "placeIdChIJ",
            "location",
            "latitude",
            "longitude",
            "address",
            "phone",
            "phoneUnformatted",
            "website",
            "countryCode",
            "price",
            "totalScore",
            "rating",
            "reviewsCount",
            "openingHours",
            "imageUrl",
            "imageUrls",
            "businessHours",
            "categoryName",
            "categories",
            "permanentlyClosed",
            "temporarilyClosed",
            "scrapedAt",
            "menu",
            "tableReservationLinks",
            "tableReservationProviders",
        )

    val ROSSIO = 38.7139 to -9.1394
    val BELEM_TOWER = 38.6916 to -9.2160
    val PORTO = 41.1496 to -8.6109

    private val week = listOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")

    fun newId() = "ChIJtest" + UUID.randomUUID().toString().replace(oldValue = "-", newValue = "")

    fun everyDay(hours: String) = week.joinToString(separator = ",", prefix = "[", postfix = "]") { """{"day":"$it","hours":"$hours"}""" }

    fun listFormat(
        id: String,
        name: String,
        at: Pair<Double, Double> = ROSSIO,
        scrapedAt: String = "2026-09-07T10:00:00.000Z",
        extra: Map<String, String> = emptyMap(),
    ) = mapOf(
        "category" to "italian",
        "name" to name,
        "placeId" to "0xd1934:0x${id.takeLast(8)}",
        "placeIdChIJ" to id,
        "latitude" to at.first.toString(),
        "longitude" to at.second.toString(),
        "address" to "Praça Dom Pedro IV 1, 1100-200 Lisboa, Portugal",
        "phone" to "+351 21 342 0607",
        "countryCode" to "PT",
        "rating" to "4.5",
        "businessHours" to """[{"day":"Monday","hours":["12–3 PM"]}]""",
        "scrapedAt" to scrapedAt,
    ) +
        extra

    fun placeFormat(
        id: String,
        title: String,
        at: Pair<Double, Double> = ROSSIO,
        scrapedAt: String = "2026-09-07T11:00:00.000Z",
        extra: Map<String, String> = emptyMap(),
    ) = mapOf(
        "category" to "no category",
        "title" to title,
        "placeId" to id,
        "location" to """{"lat":${at.first},"lng":${at.second}}""",
        "address" to "Praça Dom Pedro IV 1, 1100-200 Lisboa, Portugal",
        "website" to "https://example.pt/",
        "countryCode" to "PT",
        "price" to "€20–40",
        "totalScore" to "4.6",
        "reviewsCount" to "812",
        "openingHours" to everyDay("12 to 3\u202FPM, 7 to 11\u202FPM"),
        "categoryName" to "Pizza restaurant",
        "categories" to """["Pizza restaurant","Restaurant"]""",
        "permanentlyClosed" to "False",
        "scrapedAt" to scrapedAt,
    ) +
        extra

    fun csv(rows: List<Map<String, String>>): String =
        buildString {
            append('\uFEFF')
            appendLine(columns.joinToString(","))
            rows.forEach { row -> appendLine(columns.joinToString(",") { quote(row[it].orEmpty()) }) }
        }

    private fun quote(value: String) =
        if (value.any {
                it in ",\"\n"
            }
        ) {
            "\"" + value.replace(oldValue = "\"", newValue = "\"\"") + "\""
        } else {
            value
        }
}
