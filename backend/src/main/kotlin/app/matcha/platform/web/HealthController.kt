package app.matcha.platform.web

import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

/** A cheap liveness check for the load balancer. */
@RestController
class HealthController {
    /** 200 while the app is up. */
    @GetMapping("/health")
    fun health(): ResponseEntity<Unit> = ResponseEntity.ok().build()
}
