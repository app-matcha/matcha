package app.matcha.discovery.api

import app.matcha.discovery.application.DeckFilters
import app.matcha.discovery.application.DeckRequest
import org.springframework.web.bind.annotation.BindParam

/** The query parameters of `GET /v1/deck`. */
data class DeckParams(
    @param:BindParam("area_id") val areaId: String? = null,
    val lat: Double? = null,
    val lng: Double? = null,
    @param:BindParam("distance_km") val distanceKm: Double? = null,
    val prices: Set<Int>? = null,
    @param:BindParam("open_now") val isOpenNow: Boolean = false,
    @param:BindParam("late_night") val isLateNight: Boolean = false,
    val dietary: Set<String>? = null,
    val limit: Int = DEFAULT_LIMIT,
) {
    private companion object {
        const val DEFAULT_LIMIT = 20
    }
}

/** The deck these parameters ask for. */
internal fun DeckParams.toRequest(): DeckRequest =
    DeckRequest(
        areaId = areaId,
        lat = lat,
        lng = lng,
        distanceKm = distanceKm,
        filters =
            DeckFilters(
                prices = prices.orEmpty(),
                isOpenNow = isOpenNow,
                isLateNight = isLateNight,
                dietary = dietary.orEmpty(),
            ),
        limit = limit,
    )
