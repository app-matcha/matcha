package app.matcha.platform.web

private const val INVALID_REQUEST = "invalid_request"
private const val MAX_LATITUDE = 90.0
private const val MAX_LONGITUDE = 180.0

/** Throws a 400 `invalid_request` problem with [message] unless [condition] holds. */
inline fun requireValidRequest(
    condition: Boolean,
    message: () -> String,
) {
    if (!condition) throw invalidRequest(message())
}

fun invalidRequest(message: String) = BadRequestException(INVALID_REQUEST, message)

/** A location from optional query parameters: both [lat] and [lng] in range, or neither. */
fun coordinates(
    lat: Double?,
    lng: Double?,
): Pair<Double, Double>? {
    val hasLat = lat != null
    val hasLng = lng != null
    requireValidRequest(hasLat == hasLng) { "Give both lat and lng, or neither" }
    if (lat == null || lng == null) return null
    requireValidRequest(lat in -MAX_LATITUDE..MAX_LATITUDE) { "lat must be between -90 and 90" }
    requireValidRequest(lng in -MAX_LONGITUDE..MAX_LONGITUDE) { "lng must be between -180 and 180" }
    return lat to lng
}
