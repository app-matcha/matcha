package app.matcha.catalog.domain

class InvalidTransitionException(
    from: RestaurantStatus,
    to: RestaurantStatus,
) : RuntimeException("Cannot move a ${from.value} restaurant to ${to.value}")
