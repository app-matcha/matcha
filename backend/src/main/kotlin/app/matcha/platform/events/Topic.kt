package app.matcha.platform.events

/** A Kafka topic, one per module that publishes events. */
enum class Topic(
    /** The topic name on the broker. */
    val address: String,
) {
    /** Profiles and accounts. */
    IDENTITY("matcha.identity.v1"),

    /** Restaurants. */
    CATALOG("matcha.catalog.v1"),

    /** Decks and matches. */
    DISCOVERY("matcha.discovery.v1"),

    /** Swipes, saves and rejections. */
    INTERACTIONS("matcha.interactions.v1"),

    /** Group plans, for the groups module to come. */
    GROUPS("matcha.groups.v1"),

    /** Bookings, for the bookings module to come. */
    BOOKINGS("matcha.bookings.v1"),

    /** Rewards, for the rewards module to come. */
    REWARDS("matcha.rewards.v1"),

    /** Notifications, for the notifications module to come. */
    NOTIFICATIONS("matcha.notifications.v1"),

    /** Places read from sources. */
    INGESTION("matcha.ingestion.v1"),
}
