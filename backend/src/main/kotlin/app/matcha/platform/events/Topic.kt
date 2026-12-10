package app.matcha.platform.events

enum class Topic(
    val address: String,
) {
    IDENTITY("matcha.identity.v1"),
    CATALOG("matcha.catalog.v1"),
    DISCOVERY("matcha.discovery.v1"),
    INTERACTIONS("matcha.interactions.v1"),
    GROUPS("matcha.groups.v1"),
    BOOKINGS("matcha.bookings.v1"),
    REWARDS("matcha.rewards.v1"),
    NOTIFICATIONS("matcha.notifications.v1"),
    INGESTION("matcha.ingestion.v1"),
}
