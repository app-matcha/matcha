package app.matcha.interactions

/** What a person did with a place, as taste reads it. */
enum class Signal {
    /** They liked it in a deck. */
    LIKE,

    /** They saved it. */
    SAVE,

    /** They skipped it in a deck. */
    SKIP,

    /** They said it is not for them. */
    REJECT,
}
