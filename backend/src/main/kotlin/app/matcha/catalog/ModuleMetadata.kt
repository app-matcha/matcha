package app.matcha.catalog

import org.springframework.modulith.ApplicationModule
import org.springframework.modulith.PackageInfo

/** Marks this package as the catalog module: restaurants, curation and photos. */
@PackageInfo
@ApplicationModule(displayName = "Catalog")
class ModuleMetadata
