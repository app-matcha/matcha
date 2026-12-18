package app.matcha.platform.csv

/** A CSV file that is not shaped as its import expects, such as one without a needed column. */
class CsvFormatException(
    message: String,
    cause: Throwable? = null,
) : RuntimeException(message, cause)
