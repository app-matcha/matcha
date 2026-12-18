package app.matcha.interactions.application

import app.matcha.identity.UserDeleted
import app.matcha.identity.UserMerged
import app.matcha.interactions.domain.InteractionsRepository
import org.springframework.modulith.events.ApplicationModuleListener
import org.springframework.stereotype.Component

/** Deletes a deleted person's interactions, and moves a merged guest's interactions to their account. */
@Component
class InteractionsCleanup(
    private val interactions: InteractionsRepository,
) {
    @ApplicationModuleListener
    fun onUserDeleted(event: UserDeleted) {
        interactions.deleteUser(event.userId)
    }

    @ApplicationModuleListener
    fun onUserMerged(event: UserMerged) {
        interactions.mergeUser(from = event.fromUserId, into = event.userId)
    }
}
