@file:Suppress("ktlint:standard:filename")

package app.matcha.platform

import org.springframework.modulith.ApplicationModule
import org.springframework.modulith.PackageInfo

/**
 * Shared kernel used by every domain module: the event envelope and outbox,
 * the authenticated user, and HTTP error handling. It holds no domain logic
 * and owns no domain tables.
 */
@PackageInfo
@ApplicationModule(displayName = "Platform", type = ApplicationModule.Type.OPEN)
class ModuleMetadata
