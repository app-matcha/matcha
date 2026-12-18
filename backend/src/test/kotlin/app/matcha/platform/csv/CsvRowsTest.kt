package app.matcha.platform.csv

import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.junit.jupiter.api.Test
import java.io.StringReader

class CsvRowsTest {
    @Test
    fun `a file that starts with a byte order mark keeps its first column and every row`() {
        val rows = CsvRows.read(StringReader("\uFEFFrestaurant,kind\nfirst,hot\nsecond,new\n"), required = listOf("restaurant"))

        assertThat(rows).containsExactly(mapOf("restaurant" to "first", "kind" to "hot"), mapOf("restaurant" to "second", "kind" to "new"))
    }

    @Test
    fun `quoted values keep their commas and blank lines are skipped`() {
        val rows = CsvRows.read(StringReader("name,address\n\"Tasca, the old one\",\"Rua A, 1\"\n\n"))

        assertThat(rows).containsExactly(mapOf("name" to "Tasca, the old one", "address" to "Rua A, 1"))
    }

    @Test
    fun `a file without a needed column is refused`() {
        assertThatThrownBy {
            CsvRows.read(
                StringReader("restaurant,url\nfirst,https://a.example\n"),
                required = listOf("restaurant", "kind"),
            )
        }.isInstanceOf(CsvFormatException::class.java)
            .hasMessageContaining("kind")
    }
}
