//
//  APIProblem.swift
//  Matcha
//

nonisolated struct APIProblem: Error, Decodable, Sendable {
    var type = "about:blank"
    var title = ""
    let status: Int
    var detail: String?
    var code: String?

    var isAccountRequired: Bool { code == "account_required" }
}
