package app.matcha.platform.events

import org.springframework.modulith.NamedInterface
import org.springframework.modulith.PackageInfo

/** Domain events, their envelope and the outbox that sends them to Kafka. */
@PackageInfo
@NamedInterface("events")
class NamedInterfaceMetadata
