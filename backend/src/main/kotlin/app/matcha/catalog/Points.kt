package app.matcha.catalog

import app.matcha.platform.errors.requireValidRequest

private const val MAX_LATITUDE = 90.0
private const val MAX_LONGITUDE = 180.0

/** A location from two optional inputs: both [lat] and [lng] in range, or neither, which gives null. */
fun pointOf(
    lat: Double?,
    lng: Double?,
): Point? {
    val hasLat = lat != null
    val hasLng = lng != null
    requireValidRequest(hasLat == hasLng) { "Give both lat and lng, or neither" }
    if (lat == null || lng == null) return null
    requireValidRequest(lat in -MAX_LATITUDE..MAX_LATITUDE) { "lat must be between -90 and 90" }
    requireValidRequest(lng in -MAX_LONGITUDE..MAX_LONGITUDE) { "lng must be between -180 and 180" }
    return Point(lat, lng)
}
