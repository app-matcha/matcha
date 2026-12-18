package app.matcha.platform

import org.springframework.modulith.ApplicationModule
import org.springframework.modulith.PackageInfo

/** Marks this package as the platform module, which every other module may use. */
@PackageInfo
@ApplicationModule(displayName = "Platform")
class ModuleMetadata
