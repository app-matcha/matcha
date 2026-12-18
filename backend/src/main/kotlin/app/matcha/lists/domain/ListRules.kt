package app.matcha.lists.domain

import java.util.UUID

/** What stops a list from going live, in words a curator can act on. */
object ListRules {
    fun issues(
        list: CuratedList,
        live: Set<UUID>,
    ): List<String> {
        val issues = mutableListOf<String>()
        if (list.items.isEmpty()) issues += "the list has no places"
        if (list.badgeSlug != null && list.endsAt == null) issues += "a list with a badge needs ends_at"
        if (list.badgeSlug != null && list.badgeSlug !in Badges.SLUGS) {
            issues += "the badge ${list.badgeSlug} is not one of ${Badges.SLUGS.joinToString(", ")}"
        }
        if (list.cover != null && list.items.none { it.restaurantRef == list.cover.restaurantRef }) {
            issues += "the cover ${list.cover.restaurantRef}/${list.cover.number} is not a place on the list"
        }
        list.items.forEach { item -> issues += itemIssues(list.kind, item, live) }
        return issues
    }

    private fun itemIssues(
        kind: ListKind,
        item: ListItem,
        live: Set<UUID>,
    ): List<String> {
        val place = "${item.position}. ${item.name}"
        val photos = item.layout.photos
        return buildList {
            when {
                item.restaurantId == null -> add("$place: not in the catalog")
                item.restaurantId !in live -> add("$place: not live in the catalog")
            }
            if (item.blurb.isBlank()) add("$place: no text")
            if (kind == ListKind.TAGGED && item.tag.isNullOrBlank()) add("$place: no tag")
            if (item.photos.size < photos) add("$place: needs $photos photo${if (photos > 1) "s" else ""} for ${item.layout.value}")
        }
    }
}
