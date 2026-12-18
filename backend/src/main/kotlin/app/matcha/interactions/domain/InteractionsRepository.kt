package app.matcha.interactions.domain

import app.matcha.interactions.TasteSignal
import java.util.UUID

/** What a person did across the interactions tables, for their taste and when their account goes. */
interface InteractionsRepository {
    fun signals(userId: UUID): List<TasteSignal>

    fun deleteUser(userId: UUID)

    fun mergeUser(
        from: UUID,
        into: UUID,
    )
}
