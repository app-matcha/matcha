//
//  DiscoverViewModel+State.swift
//  Matcha
//

extension DiscoverViewModel {
    /// What Home shows: the deck, its loading placeholder, or why there is no deck.
    enum State {
        case loading
        case loaded
        case empty
        case failed
    }
}
