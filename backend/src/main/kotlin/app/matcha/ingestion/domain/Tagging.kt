package app.matcha.ingestion.domain

/** Suggests catalog tags for a scraped place from its Google categories and the list it was scraped from. */
object Tagging {
    // Each tag with the Google categories and the scrape list names that suggest it.
    private val sources =
        mapOf(
            "african" to Sources(categories = listOf("african restaurant", "cape verdean restaurant")),
            "argentinian" to Sources(categories = listOf("argentinian restaurant")),
            "armenian" to Sources(categories = listOf("armenian restaurant")),
            "asian" to
                Sources(categories = listOf("asian restaurant", "pan-asian restaurant", "southeast asian restaurant"), isListName = true),
            "brazilian" to Sources(categories = listOf("brazilian restaurant")),
            "burger" to Sources(categories = listOf("hamburger restaurant")),
            "cantonese" to Sources(categories = listOf("cantonese restaurant")),
            "chinese" to Sources(categories = listOf("chinese restaurant", "sichuan restaurant")),
            "georgian" to Sources(categories = listOf("georgian restaurant")),
            "grill" to Sources(categories = listOf("grill", "bar & grill", "barbecue restaurant")),
            "italian" to Sources(categories = listOf("italian restaurant", "pasta shop"), isListName = true),
            "japanese" to Sources(categories = listOf("japanese restaurant", "authentic japanese restaurant", "ramen restaurant")),
            "lebanese" to Sources(categories = listOf("lebanese restaurant")),
            "meat" to Sources(categories = listOf("meat dish restaurant")),
            "mediterranean" to Sources(categories = listOf("mediterranean restaurant"), isListName = true),
            "mexican" to Sources(categories = listOf("mexican restaurant"), isListName = true),
            "peruvian" to Sources(categories = listOf("peruvian restaurant")),
            "pizza" to Sources(categories = listOf("pizza restaurant")),
            "portuguese" to Sources(categories = listOf("portuguese restaurant"), listNames = listOf("tascas"), isListName = true),
            "seafood" to
                Sources(categories = listOf("seafood restaurant", "fish restaurant", "oyster bar restaurant"), listNames = listOf("fish")),
            "steakhouse" to Sources(categories = listOf("steak house"), listNames = listOf("steak")),
            "sushi" to Sources(categories = listOf("sushi restaurant")),
            "tapas" to Sources(categories = listOf("tapas restaurant", "small plates restaurant")),
            "turkish" to Sources(categories = listOf("turkish restaurant")),
            "ukrainian" to Sources(categories = listOf("ukrainian restaurant")),
            "vietnamese" to Sources(categories = listOf("vietnamese restaurant")),
            "bakery" to Sources(categories = listOf("bakery", "pastry shop", "patisserie"), isListName = true),
            "brunch" to Sources(categories = listOf("brunch restaurant", "breakfast restaurant"), listNames = listOf("breakfast")),
            "coffee" to Sources(categories = listOf("coffee shop", "cafe", "espresso bar", "coffee roastery")),
            "fado" to Sources(categories = listOf("fado restaurant")),
            "fine-dining" to Sources(categories = listOf("fine dining restaurant"), listNames = listOf("michelin")),
            "healthy-food" to Sources(categories = listOf("health food restaurant")),
            "ice-cream" to Sources(categories = listOf("ice cream shop")),
            "juice" to Sources(categories = listOf("juice shop")),
            "pub" to Sources(categories = listOf("pub", "gastropub")),
            "snack-bar" to Sources(categories = listOf("snack bar")),
            "street-food" to Sources(categories = listOf("hawker stall")),
        )

    private val byCategory = sources.flatMap { (tag, from) -> from.categories.map { it to tag } }.toMap()

    private val byList =
        sources.flatMap { (tag, from) -> (from.listNames + listOfNotNull(tag.takeIf { from.isListName })).map { it to tag } }.toMap()

    fun suggest(
        categories: Collection<String>,
        list: String?,
    ): List<String> =
        (categories.mapNotNull { byCategory[it.trim().lowercase()] } + listOfNotNull(list?.run { byList[trim().lowercase()] }))
            .distinct()
            .sorted()

    private data class Sources(
        val categories: List<String>,
        val listNames: List<String> = emptyList(),
        /** A scrape list named like the tag suggests it too. */
        val isListName: Boolean = false,
    )
}
