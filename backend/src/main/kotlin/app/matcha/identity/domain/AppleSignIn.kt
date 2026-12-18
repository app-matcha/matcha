package app.matcha.identity.domain

/** Sign in with Apple, whose tokens must be revoked when an account is deleted (App Review Guideline 5.1.1(v)). */
interface AppleSignIn {
    /** Revokes the tokens behind [authorizationCode]. Never throws: Apple being down must not stop an account deletion. */
    fun revoke(authorizationCode: String)
}
