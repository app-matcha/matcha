package app.matcha

import org.junit.jupiter.api.Test
import org.springframework.modulith.core.ApplicationModules
import org.springframework.modulith.docs.Documenter

class ModularityTest {
    private val modules = ApplicationModules.of(MatchaApplication::class.java)

    @Test
    fun `modules respect their boundaries`() {
        modules.verify()
    }

    @Test
    fun `module diagrams are written to build-modulith`() {
        Documenter(modules).writeModulesAsPlantUml().writeIndividualModulesAsPlantUml()
    }
}
