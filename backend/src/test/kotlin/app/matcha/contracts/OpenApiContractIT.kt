package app.matcha.contracts

import app.matcha.support.Contracts
import app.matcha.support.IntegrationTest
import com.atlassian.oai.validator.OpenApiInteractionValidator
import com.atlassian.oai.validator.mockmvc.OpenApiValidationMatchers.openApi
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.beans.factory.annotation.Qualifier
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.get
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping

/**
 * Keeps the API in step with `contracts/openapi.yaml` (constitution principle II).
 *
 * Every endpoint the app serves must be in the contract, and responses checked
 * here must match their schema. Feature tests use [validator] the same way for
 * their own endpoints.
 */
@IntegrationTest
class OpenApiContractIT(
    @Autowired val mvc: MockMvc,
    @Autowired @Qualifier("requestMappingHandlerMapping") val mappings: RequestMappingHandlerMapping,
) {
    @Test
    fun `every endpoint the app serves is in the contract`() {
        val contract =
            Contracts.openApi["paths"]
                .properties()
                .flatMap { (path, item) ->
                    item
                        .fieldNames()
                        .asSequence()
                        .map { "${it.uppercase()} ${normalise(path)}" }
                        .toList()
                }.toSet()
        val served =
            mappings.handlerMethods.keys
                .filterNot { info -> info.patternValues.all { it == "/error" || it.startsWith("/__test/") } }
                .flatMap { info ->
                    val methods = info.methodsCondition.methods.ifEmpty { error("$info accepts every HTTP method") }
                    info.patternValues.flatMap { path -> methods.map { "$it ${normalise(path)}" } }
                }

        assertThat(served).isNotEmpty.allSatisfy { assertThat(contract).contains(it) }
    }

    @Test
    fun `health matches the contract`() {
        mvc.get("/health").andExpect { match(openApi().isValid(validator)) }
    }

    @Test
    fun `a 401 matches the contract's Problem schema`() {
        mvc.get("/v1/me").andExpect {
            status { isUnauthorized() }
            match(openApi().isValid(validator))
        }
    }

    private fun normalise(path: String) = path.replace(Regex("\\{[^}]+}"), "{}")

    companion object {
        val validator: OpenApiInteractionValidator =
            OpenApiInteractionValidator.createForSpecificationUrl(Contracts.openApiPath.toUri().toString()).build()
    }
}
