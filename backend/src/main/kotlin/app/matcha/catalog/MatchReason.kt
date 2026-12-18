package app.matcha.catalog

/** One reason a card fits a person, which the app turns into words. */
data class MatchReason(
    /** What kind of reason, such as `liked`, `price`, `distance`, `open_until` or `dietary`. */
    val kind: String,
    /** The values the app fills the reason in with. */
    val values: Map<String, Any>,
)
