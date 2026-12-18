package app.matcha.ingestion.domain

// NOTE: a lookup table, where the same tag on many rows is the data.
@Suppress("StringLiteralDuplication")
object Tagging {
    private val byCategory =
        mapOf(
            "african restaurant" to "african",
            "cape verdean restaurant" to "african",
            "argentinian restaurant" to "argentinian",
            "armenian restaurant" to "armenian",
            "asian restaurant" to "asian",
            "pan-asian restaurant" to "asian",
            "southeast asian restaurant" to "asian",
            "brazilian restaurant" to "brazilian",
            "hamburger restaurant" to "burger",
            "cantonese restaurant" to "cantonese",
            "chinese restaurant" to "chinese",
            "sichuan restaurant" to "chinese",
            "georgian restaurant" to "georgian",
            "grill" to "grill",
            "bar & grill" to "grill",
            "barbecue restaurant" to "grill",
            "italian restaurant" to "italian",
            "pasta shop" to "italian",
            "japanese restaurant" to "japanese",
            "authentic japanese restaurant" to "japanese",
            "ramen restaurant" to "japanese",
            "lebanese restaurant" to "lebanese",
            "meat dish restaurant" to "meat",
            "mediterranean restaurant" to "mediterranean",
            "mexican restaurant" to "mexican",
            "peruvian restaurant" to "peruvian",
            "pizza restaurant" to "pizza",
            "portuguese restaurant" to "portuguese",
            "seafood restaurant" to "seafood",
            "fish restaurant" to "seafood",
            "oyster bar restaurant" to "seafood",
            "steak house" to "steakhouse",
            "sushi restaurant" to "sushi",
            "tapas restaurant" to "tapas",
            "small plates restaurant" to "tapas",
            "turkish restaurant" to "turkish",
            "ukrainian restaurant" to "ukrainian",
            "vietnamese restaurant" to "vietnamese",
            "bakery" to "bakery",
            "pastry shop" to "bakery",
            "patisserie" to "bakery",
            "brunch restaurant" to "brunch",
            "breakfast restaurant" to "brunch",
            "coffee shop" to "coffee",
            "cafe" to "coffee",
            "espresso bar" to "coffee",
            "coffee roastery" to "coffee",
            "fado restaurant" to "fado",
            "fine dining restaurant" to "fine-dining",
            "health food restaurant" to "healthy-food",
            "ice cream shop" to "ice-cream",
            "juice shop" to "juice",
            "pub" to "pub",
            "gastropub" to "pub",
            "snack bar" to "snack-bar",
            "hawker stall" to "street-food",
        )

    private val byList =
        mapOf(
            "asian" to "asian",
            "italian" to "italian",
            "mexican" to "mexican",
            "fish" to "seafood",
            "steak" to "steakhouse",
            "bakery" to "bakery",
            "michelin" to "fine-dining",
            "breakfast" to "brunch",
            "tascas" to "portuguese",
            "portuguese" to "portuguese",
            "mediterranean" to "mediterranean",
        )

    fun suggest(
        categories: Collection<String>,
        list: String?,
    ): List<String> =
        (categories.mapNotNull { byCategory[it.trim().lowercase()] } + listOfNotNull(list?.trim()?.lowercase()?.let(byList::get)))
            .distinct()
            .sorted()
}
