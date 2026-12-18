package app.matcha.ingestion

import org.springframework.modulith.ApplicationModule
import org.springframework.modulith.PackageInfo

/** Marks this package as the ingestion module: reading scraped places into the catalog. */
@PackageInfo
@ApplicationModule(displayName = "Ingestion")
class ModuleMetadata
