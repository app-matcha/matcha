package app.matcha.catalog

/** A field the import can take from a source. */
enum class ImportedField(
    /** The name changes and events use for the field. */
    val value: String,
) {
    /** The restaurant name. */
    NAME("name"),

    /** The coordinates. */
    LOCATION("location"),

    /** The tags the source categories map to. */
    TAGS("tags"),

    /** Whether the place has closed for good. */
    PERMANENTLY_CLOSED("permanently_closed"),

    /** Whether the place is closed for now. */
    TEMPORARILY_CLOSED("temporarily_closed"),
}
