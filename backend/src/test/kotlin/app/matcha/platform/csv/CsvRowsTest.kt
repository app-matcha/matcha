package app.matcha.platform.csv

import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test
import java.io.StringReader

class CsvRowsTest {
    @Test
    fun `a file that starts with a byte order mark keeps its first column and every row`() {
        val file =
            """
            ${BYTE_ORDER_MARK}restaurant,kind
            first,hot
            second,new
            """.trimIndent()

        val rows = StringReader(file).use { reader -> CsvRows.read(reader, required = listOf("restaurant")) }

        assertThat(rows).containsExactly(mapOf("restaurant" to "first", "kind" to "hot"), mapOf("restaurant" to "second", "kind" to "new"))
    }

    @Test
    fun `quoted values keep their commas and blank lines are skipped`() {
        val file =
            """
            name,address
            "Tasca, the old one","Rua A, 1"

            Cafe,"Rua B, 2"
            """.trimIndent()

        val rows = StringReader(file).use { reader -> CsvRows.read(reader) }

        assertThat(rows).containsExactly(
            mapOf("name" to "Tasca, the old one", "address" to "Rua A, 1"),
            mapOf("name" to "Cafe", "address" to "Rua B, 2"),
        )
    }

    @Test
    fun `a file without a needed column is refused`() {
        val file =
            """
            restaurant,url
            first,https://a.example
            """.trimIndent()

        assertThatThrownBy {
            StringReader(file).use { reader -> CsvRows.read(reader, required = listOf("restaurant", "kind")) }
        }.isInstanceOf(CsvFormatException::class.java)
            .hasMessageContaining("kind")
    }

    private companion object {
        const val BYTE_ORDER_MARK = '\uFEFF'
    }
}
