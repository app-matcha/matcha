//
//  EmailCodeRequest.swift
//  Matcha
//

/// A 6-digit code on its way to `email`. A new email is linked to the guest in place,
/// so the user id and everything on the phone carry over; an email that already has an
/// account signs into that account instead.
struct EmailCodeRequest: Hashable {
    let email: String
    let linksGuest: Bool
}
