package app.matcha

import com.tngtech.archunit.core.importer.ClassFileImporter
import com.tngtech.archunit.core.importer.ImportOption
import com.tngtech.archunit.library.Architectures.layeredArchitecture
import org.junit.jupiter.api.Test

class LayeringTest {
    private val classes =
        ClassFileImporter()
            .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
            .importPackages("app.matcha")

    @Test
    fun `every module is layered api, application, domain, infrastructure`() {
        layeredArchitecture()
            .consideringOnlyDependenciesInLayers()
            .withOptionalLayers(true)
            .layer("api")
            .definedBy("app.matcha.(*).api..")
            .layer("application")
            .definedBy("app.matcha.(*).application..")
            .layer("domain")
            .definedBy("app.matcha.(*).domain..")
            .layer("infrastructure")
            .definedBy("app.matcha.(*).infrastructure..")
            .whereLayer("api")
            .mayNotBeAccessedByAnyLayer()
            .whereLayer("application")
            .mayOnlyBeAccessedByLayers("api")
            .whereLayer("infrastructure")
            .mayOnlyBeAccessedByLayers("application")
            .whereLayer("domain")
            .mayOnlyBeAccessedByLayers("application", "infrastructure")
            .allowEmptyShould(true)
            .check(classes)
    }
}
