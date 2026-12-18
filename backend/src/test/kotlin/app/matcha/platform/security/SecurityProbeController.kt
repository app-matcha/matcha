package app.matcha.platform.security

import org.springframework.test.web.servlet.get
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

@RestController
class SecurityProbeController {
    @GetMapping("/__test/whoami")
    fun whoami(user: CurrentUser) = user

    @GetMapping("/__test/account-only")
    fun accountOnly(user: CurrentUser): Map<String, String> {
        user.requireAccount()
        return mapOf("ok" to "yes")
    }
}
