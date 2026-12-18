package app.matcha.discovery.application

import app.matcha.catalog.CardFit
import app.matcha.catalog.RestaurantCard
import app.matcha.catalog.RestaurantCards
import app.matcha.catalog.RestaurantFits
import app.matcha.discovery.MatchMade
import app.matcha.discovery.domain.CravingRepository
import app.matcha.discovery.domain.Taste
import app.matcha.identity.PreferencesUpdated
import app.matcha.identity.UserDeleted
import app.matcha.identity.UserMerged
import app.matcha.interactions.Matches
import app.matcha.interactions.TasteSignals
import org.springframework.context.ApplicationEventPublisher
import org.springframework.modulith.events.ApplicationModuleListener
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import java.util.UUID

@Service
@Transactional
class TasteService(
    private val signals: TasteSignals,
    private val restaurants: RestaurantCards,
    private val cravings: CravingRepository,
    private val events: ApplicationEventPublisher,
    private val properties: DiscoveryProperties,
) : Matches,
    RestaurantFits {
    @Transactional(readOnly = true)
    fun taste(userId: UUID): Taste {
        val recorded = signals.signals(userId)
        val traits = restaurants.traits(recorded.map { it.restaurantId }.toSet())
        return Taste.fromSignals(
            recorded.mapNotNull { signal ->
                traits[signal.restaurantId]?.let { it to signal.signal }
            },
            cravings.cravings(userId),
        )
    }

    @Transactional(readOnly = true)
    override fun matchFit(
        userId: UUID,
        restaurantId: UUID,
    ): Int? {
        val taste = taste(userId).takeIf { it.isKnown } ?: return null
        return taste.fit(restaurants.traits(listOf(restaurantId))[restaurantId]).takeIf { it >= properties.matchThreshold }
    }

    override fun matched(
        userId: UUID,
        restaurantId: UUID,
        deckId: UUID?,
        tasteFit: Int,
    ) = events.publishEvent(MatchMade(userId, restaurantId, tasteFit, deckId))

    @Transactional(readOnly = true)
    override fun fit(
        userId: UUID,
        card: RestaurantCard,
    ): CardFit? {
        val taste = taste(userId).takeIf { it.isKnown } ?: return null
        val traits = restaurants.traits(listOf(card.id))[card.id]
        return CardFit(taste.fit(traits), taste.reasons(card, traits))
    }

    @ApplicationModuleListener
    fun onPreferencesUpdated(event: PreferencesUpdated) = cravings.set(event.userId, event.cravings)

    @ApplicationModuleListener
    fun onUserDeleted(event: UserDeleted) = cravings.deleteUser(event.userId)

    @ApplicationModuleListener
    fun onUserMerged(event: UserMerged) = cravings.mergeUser(from = event.fromUserId, into = event.userId)
}
