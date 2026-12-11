package app.matcha.interactions.application

import app.matcha.interactions.TasteSignal
import app.matcha.interactions.TasteSignals
import app.matcha.interactions.domain.InteractionsRepository
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

@Service
@Transactional(readOnly = true)
class TasteSignalQueries(
    private val interactions: InteractionsRepository,
) : TasteSignals {
    override fun signals(userId: UUID): List<TasteSignal> = interactions.signals(userId)
}
