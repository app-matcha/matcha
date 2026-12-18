package app.matcha.platform.events

/** The thing an event is about, as the envelope names it. */
data class AggregateRef(
    /** What kind of thing, such as `user` or `restaurant`. */
    val type: String,
    /** Its id. */
    val id: String,
)
