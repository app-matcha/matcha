package app.matcha.identity

import org.springframework.modulith.ApplicationModule
import org.springframework.modulith.PackageInfo

/** Marks this package as the identity module: profiles, preferences and accounts. */
@PackageInfo
@ApplicationModule(displayName = "Identity")
class ModuleMetadata
