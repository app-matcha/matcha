package app.matcha.platform.csv

import tools.jackson.dataformat.csv.CsvMapper
import tools.jackson.dataformat.csv.CsvReadFeature
import java.io.Reader

/** Reads a CSV with a header row into one map per row, keyed by column name. */
object CsvRows {
    private const val BYTE_ORDER_MARK = "\uFEFF"
    private val csv = CsvMapper.builder().enable(CsvReadFeature.WRAP_AS_ARRAY, CsvReadFeature.SKIP_EMPTY_LINES).build()

    /**
     * The rows of [reader], after a byte order mark if the file starts with one (spreadsheets write it). Fails with a
     * [CsvFormatException] when the header lacks any of the [required] columns.
     */
    fun read(
        reader: Reader,
        required: Collection<String> = emptyList(),
    ): List<Map<String, String>> {
        val lines =
            csv
                .readerForListOf(String::class.java)
                .readValues<List<String>>(reader.readText().removePrefix(BYTE_ORDER_MARK))
                .readAll()
        val header = lines.firstOrNull().orEmpty().map { it.trim() }
        val missing = required.filterNot { it in header }
        if (missing.isNotEmpty()) throw CsvFormatException("The CSV needs a ${missing.joinToString(" and ")} column")
        return lines.drop(1).map { values -> header.zip(values).toMap() }
    }
}
