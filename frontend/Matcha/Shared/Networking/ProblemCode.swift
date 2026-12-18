//
//  ProblemCode.swift
//  Matcha
//

/// The machine-readable `code` of an `APIProblem`. The server can add codes, so this is open, not an enum.
nonisolated struct ProblemCode: RawRepresentable, Hashable, Decodable, Sendable {
    let rawValue: String

    init(rawValue: String) {
        self.rawValue = rawValue
    }

    init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }
}

nonisolated extension ProblemCode {
    static let accountClosed = Self(rawValue: "account_closed")
    static let accountRequired = Self(rawValue: "account_required")
    static let invalidRequest = Self(rawValue: "invalid_request")
    static let usernameTaken = Self(rawValue: "username_taken")
}
