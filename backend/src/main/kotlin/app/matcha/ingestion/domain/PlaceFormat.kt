package app.matcha.ingestion.domain

import java.io.Reader

interface PlaceFormat {
    fun read(reader: Reader): List<SourceRecord>

    fun parse(record: SourceRecord): Parsed
}
