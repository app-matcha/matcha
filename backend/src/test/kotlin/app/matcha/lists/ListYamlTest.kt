package app.matcha.lists

import app.matcha.lists.api.ListYaml
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test

class ListYamlTest {
    @Test
    fun `dates that are not dates are reported instead of dropped`() {
        val file =
            ListYaml.read(
                """
                slug: summer
                checked: last week
                starts_at: 2026-06-01
                ends_at: soon
                """.trimIndent(),
            )

        assertThat(file.checked).isNull()
        assertThat(file.startsAt).isNotNull()
        assertThat(file.unreadable).containsExactly(
            "checked must be a date such as 2026-12-31",
            "ends_at must be a date such as 2026-12-31 or an instant such as 2026-12-31T18:00:00Z",
        )
    }
}
