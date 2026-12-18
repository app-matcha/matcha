package app.matcha.platform.events

/** Names an event type and the topic it goes to. */
@Target(AnnotationTarget.CLASS)
@Retention(AnnotationRetention.RUNTIME)
annotation class EventType(
    /** The type, such as `user.onboarded`. */
    val name: String,
    /** The topic. */
    val topic: Topic,
    /** The version of the payload shape. */
    val version: Int = 1,
)
