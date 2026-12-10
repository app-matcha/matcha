package app.matcha.support

import com.fasterxml.jackson.databind.JsonNode
import com.fasterxml.jackson.databind.ObjectMapper
import com.fasterxml.jackson.databind.node.ObjectNode
import com.fasterxml.jackson.dataformat.yaml.YAMLFactory
import com.networknt.schema.SchemaRegistry
import com.networknt.schema.SpecificationVersion
import java.nio.file.Path

/** The contract files in `contracts/` at the repository root. */
object Contracts {
    private val dir: Path =
        Path.of(System.getProperty("matcha.contracts.dir") ?: error("matcha.contracts.dir is not set; run tests through Gradle"))
    val openApiPath: Path = dir.resolve("openapi.yaml")
    private val yaml = ObjectMapper(YAMLFactory())
    val openApi: JsonNode by lazy { yaml.readTree(openApiPath.toFile()) }
    val asyncApi: JsonNode by lazy { yaml.readTree(dir.resolve("asyncapi.yaml").toFile()) }
    private val schemas = SchemaRegistry.withDefaultDialect(SpecificationVersion.DRAFT_2020_12)

    /** Validates a JSON document against a schema inside the AsyncAPI file, given as a JSON pointer. */
    fun validateAsyncApi(
        pointer: String,
        json: String,
    ): List<String> {
        val root = (asyncApi.deepCopy<JsonNode>() as ObjectNode).put("\$ref", "#$pointer")
        return schemas.getSchema(root).validate(ObjectMapper().readTree(json)).map { it.toString() }
    }
}
