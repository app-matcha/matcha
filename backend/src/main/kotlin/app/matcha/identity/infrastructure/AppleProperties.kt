package app.matcha.identity.infrastructure

import org.springframework.boot.context.properties.ConfigurationProperties

/** The Sign in with Apple key from Certificates, Identifiers & Profiles; `clientId` is the app's bundle id. */
@ConfigurationProperties("matcha.apple")
data class AppleProperties(
    val teamId: String = "",
    val keyId: String = "",
    val clientId: String = "",
    /** The `.p8` file's contents (PKCS #8 PEM). */
    val privateKey: String = "",
    val url: String = "https://appleid.apple.com",
) {
    init {
        val set = listOf(teamId, keyId, clientId, privateKey).count { it.isNotBlank() }
        check(set == 0 || set == FIELDS) {
            "Set all of APPLE_TEAM_ID, APPLE_KEY_ID, APPLE_CLIENT_ID and APPLE_PRIVATE_KEY, or none of them"
        }
    }

    private companion object {
        const val FIELDS = 4
    }
}
