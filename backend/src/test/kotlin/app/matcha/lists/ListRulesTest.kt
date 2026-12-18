package app.matcha.lists

import app.matcha.lists.domain.CuratedList
import app.matcha.lists.domain.ItemLayout
import app.matcha.lists.domain.ListItem
import app.matcha.lists.domain.ListKind
import app.matcha.lists.domain.ListRules
import app.matcha.lists.domain.ListStatus
import app.matcha.lists.domain.PhotoRef
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import java.time.Instant
import java.util.UUID

class ListRulesTest {
    private val live = UUID.randomUUID()

    private fun item(
        restaurantId: UUID? = live,
        layout: ItemLayout = ItemLayout.LEAD,
        photos: List<Int> = listOf(1),
        tag: String? = "Date night",
        blurb: String = "A steakhouse that dry-ages its beef on site.",
    ) = ListItem(
        position = 1,
        restaurantId = restaurantId,
        restaurantRef = "sala-de-corte",
        placeId = null,
        name = "Sala de Corte",
        tag = tag,
        blurb = blurb,
        orderLine = null,
        layout = layout,
        photos = photos,
    )

    private fun list(
        vararg items: ListItem,
        kind: ListKind = ListKind.TAGGED,
        badge: String? = null,
        endsAt: Instant? = null,
        cover: PhotoRef? = null,
    ) = CuratedList(
        id = UUID.randomUUID(),
        slug = "cais-do-sodre",
        cityId = "lisbon",
        kind = kind,
        status = ListStatus.DRAFT,
        title = "Cais do Sodré",
        lede = null,
        closing = null,
        cover = cover,
        startsAt = null,
        endsAt = endsAt,
        badgeSlug = badge,
        isFeatured = false,
        position = 0,
        checkedOn = null,
        issues = emptyList(),
        items = items.toList(),
    )

    @Test
    fun `a list whose places are live, written and have their photos can go live`() {
        assertThat(ListRules.issues(list(item(), cover = PhotoRef("sala-de-corte", 1)), setOf(live))).isEmpty()
    }

    @Test
    fun `a place missing from the catalog or not live blocks the list`() {
        assertThat(ListRules.issues(list(item(restaurantId = null)), setOf(live))).containsExactly("1. Sala de Corte: not in the catalog")
        assertThat(ListRules.issues(list(item(restaurantId = UUID.randomUUID())), setOf(live)))
            .containsExactly("1. Sala de Corte: not live in the catalog")
    }

    @Test
    fun `each layout needs its photos, and a pair needs two`() {
        assertThat(
            ListRules.issues(list(item(photos = emptyList())), setOf(live)),
        ).containsExactly("1. Sala de Corte: needs 1 photo for lead")
        assertThat(ListRules.issues(list(item(layout = ItemLayout.PAIR)), setOf(live)))
            .containsExactly("1. Sala de Corte: needs 2 photos for pair")
    }

    @Test
    fun `tagged places need a tag, ranked ones do not`() {
        assertThat(ListRules.issues(list(item(tag = null)), setOf(live))).containsExactly("1. Sala de Corte: no tag")
        assertThat(ListRules.issues(list(item(tag = null), kind = ListKind.RANKED), setOf(live))).isEmpty()
    }

    @Test
    fun `a badge list needs an end date`() {
        assertThat(ListRules.issues(list(item(), badge = "asian"), setOf(live))).containsExactly("a list with a badge needs ends_at")
        assertThat(ListRules.issues(list(item(), badge = "asian", endsAt = Instant.parse("2027-01-31T00:00:00Z")), setOf(live)))
            .isEmpty()
    }

    @Test
    fun `a badge must be a coin the app ships`() {
        assertThat(ListRules.issues(list(item(), badge = "top-5-asian", endsAt = Instant.parse("2027-01-31T00:00:00Z")), setOf(live)))
            .containsExactly(
                "the badge top-5-asian is not one of asian, sushi, italian, old-school, petiscos, tasting, cais, principe",
            )
    }

    @Test
    fun `the cover must be a place on the list`() {
        assertThat(ListRules.issues(list(item(), cover = PhotoRef("galeto", 1)), setOf(live)))
            .containsExactly("the cover galeto/1 is not a place on the list")
    }

    @Test
    fun `a photo reference reads restaurant and number`() {
        assertThat(PhotoRef.parse("galeto/2")).isEqualTo(PhotoRef("galeto", 2))
        assertThat(PhotoRef.parse("galeto")).isNull()
        assertThat(PhotoRef.parse("galeto/0")).isNull()
    }
}
