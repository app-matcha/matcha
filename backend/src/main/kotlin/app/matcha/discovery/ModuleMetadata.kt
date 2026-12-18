package app.matcha.discovery

import org.springframework.modulith.ApplicationModule
import org.springframework.modulith.PackageInfo

/** Marks this package as the discovery module: decks, taste and matches. */
@PackageInfo
@ApplicationModule(displayName = "Discovery")
class ModuleMetadata
