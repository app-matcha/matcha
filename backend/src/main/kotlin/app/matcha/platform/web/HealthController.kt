package app.matcha.platform.web

import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

/** Liveness for the reverse proxy (`/health` in the OpenAPI contract). Readiness is on the management port. */
@RestController
class HealthController {
    @GetMapping("/health")
    fun health(): ResponseEntity<Void> = ResponseEntity.ok().build()
}
