package app.matcha.catalog.infrastructure

import app.matcha.catalog.domain.AreaBoundary
import app.matcha.catalog.domain.AreaSource
import app.matcha.catalog.domain.City
import app.matcha.catalog.domain.CityAreas
import org.springframework.boot.context.properties.ConfigurationProperties
import org.springframework.core.io.ResourceLoader
import org.springframework.stereotype.Component
import tools.jackson.databind.JsonNode
import tools.jackson.databind.json.JsonMapper

@ConfigurationProperties("matcha.catalog.areas")
data class AreaFiles(
    val files: List<String> = listOf("classpath:catalog/areas-lisbon.geojson"),
)

@Component
class GeoJsonAreaSource(
    private val files: AreaFiles,
    private val resources: ResourceLoader,
    private val mapper: JsonMapper,
) : AreaSource {
    override fun load(): List<CityAreas> =
        files.files.map { location ->
            val root = resources.getResource(location).inputStream.use { mapper.readTree(it) }
            val city = root.required("city")
            val cityId = city.required("id").asString()
            CityAreas(
                city =
                    City(
                        id = cityId,
                        name = city.required("name").asString(),
                        countryCode = city.required("country_code").asString(),
                        timezone = city.required("timezone").asString(),
                    ),
                areas =
                    root.required("features").values().map { feature ->
                        val properties = feature.required("properties")
                        AreaBoundary(
                            id = properties.required("id").asString(),
                            cityId = cityId,
                            name = properties.required("name").asString(),
                            code = properties.get("code")?.asString(),
                            geoJson = mapper.writeValueAsString(feature.required("geometry")),
                        )
                    },
            )
        }

    private fun JsonNode.required(field: String): JsonNode = get(field) ?: error("Area file is missing $field")
}
