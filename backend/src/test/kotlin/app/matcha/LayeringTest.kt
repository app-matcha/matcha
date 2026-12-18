package app.matcha

import com.tngtech.archunit.base.DescribedPredicate
import com.tngtech.archunit.core.domain.JavaClass
import com.tngtech.archunit.core.importer.ClassFileImporter
import com.tngtech.archunit.core.importer.ImportOption
import com.tngtech.archunit.library.Architectures.layeredArchitecture
import org.junit.jupiter.api.Test

class LayeringTest {
    private val classes =
        ClassFileImporter()
            .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
            .importPackages("app.matcha")

    private val inModuleTopLevelPackage =
        DescribedPredicate.describe<JavaClass>("in a module's top-level package") { type ->
            val module = type.packageName.removePrefix("app.matcha.")
            type.packageName.startsWith("app.matcha.") && '.' !in module && module != "platform"
        }

    @Test
    fun `every class is in a layer and every module is layered api, application, domain, infrastructure`() {
        layeredArchitecture()
            .consideringOnlyDependenciesInAnyPackage("app.matcha..")
            .ensureAllClassesAreContainedInArchitecture()
            .layer("boot")
            .definedBy("app.matcha")
            .layer("published")
            .definedBy(inModuleTopLevelPackage)
            .layer("api")
            .definedBy("app.matcha.(*).api..")
            .layer("application")
            .definedBy("app.matcha.(*).application..")
            .layer("domain")
            .definedBy("app.matcha.(*).domain..")
            .layer("infrastructure")
            .definedBy("app.matcha.(*).infrastructure..")
            .layer("platform")
            .definedBy("app.matcha.platform..")
            .whereLayer("boot")
            .mayNotBeAccessedByAnyLayer()
            .whereLayer("published")
            .mayOnlyBeAccessedByLayers("api", "application", "domain", "infrastructure")
            .whereLayer("api")
            .mayNotBeAccessedByAnyLayer()
            .whereLayer("application")
            .mayOnlyBeAccessedByLayers("api")
            .whereLayer("domain")
            .mayOnlyBeAccessedByLayers("application", "infrastructure")
            .whereLayer("infrastructure")
            .mayNotBeAccessedByAnyLayer()
            .whereLayer("platform")
            .mayOnlyBeAccessedByLayers("boot", "published", "api", "application", "domain", "infrastructure")
            .check(classes)
    }
}
