package app.matcha.support

import com.fasterxml.jackson.databind.JsonNode
import com.fasterxml.jackson.databind.ObjectMapper
import com.fasterxml.jackson.databind.node.ObjectNode
import com.fasterxml.jackson.dataformat.yaml.YAMLFactory
import com.networknt.schema.SchemaRegistry
import com.networknt.schema.SpecificationVersion
import java.nio.file.Path

object Contracts {
    private val dir: Path =
        Path.of(System.getProperty("matcha.contracts.dir") ?: error("matcha.contracts.dir is not set; run tests through Gradle"))
    val openApiPath: Path = dir.resolve("openapi.yaml")
    private val yaml = ObjectMapper(YAMLFactory())
    private val json = ObjectMapper()
    val openApi: JsonNode by lazy { yaml.readTree(openApiPath.toFile()) }
    val asyncApi: JsonNode by lazy { yaml.readTree(dir.resolve("asyncapi.yaml").toFile()) }
    private val schemas = SchemaRegistry.withDefaultDialect(SpecificationVersion.DRAFT_7)

    fun validateAsyncApi(
        pointer: String,
        document: String,
    ): List<String> {
        val root = (asyncApi.deepCopy<JsonNode>() as ObjectNode).put("\$ref", "#$pointer")
        return schemas
            .getSchema(root)
            .validate(json.readTree(document)) { it.executionConfig { config -> config.formatAssertionsEnabled(true) } }
            .map { it.toString() }
    }

    fun validateEvent(document: String): List<String> {
        val type = json.readTree(document)["type"]?.asText() ?: return listOf("event has no type")
        val message =
            asyncApi["components"]["messages"]
                .properties()
                .firstOrNull { it.value["name"].asText() == type }
                ?.key
                ?: return listOf("$type is not a message in asyncapi.yaml")
        return validateAsyncApi("/components/messages/$message/payload", document)
    }
}
