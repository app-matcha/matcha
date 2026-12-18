package app.matcha.support

import org.springframework.jdbc.core.JdbcTemplate

/** The single value [sql] selects; fails the test when the row is missing or the value is null. */
inline fun <reified T : Any> JdbcTemplate.single(
    sql: String,
    vararg args: Any,
): T = checkNotNull(queryForObject(sql, T::class.java, *args)) { "No value for: $sql" }
