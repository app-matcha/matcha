//
//  APIProblem.swift
//  Matcha
//

/// An RFC 9457 problem the backend answers with, or one made from the status when the body isn't one.
nonisolated struct APIProblem: Error, Decodable, Sendable {
    var type = "about:blank"
    var title = ""
    let status: Int
    var detail: String?
    var code: ProblemCode?

    /// A client error the same request will hit again, so retrying it can't help.
    var isPermanent: Bool {
        (400..<500).contains(status) && ![408, 429].contains(status)
    }
}

nonisolated extension APIProblem {
    /// Only `status` is required: RFC 9457 lets a problem leave out the rest, and `type` then means about:blank.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        status = try container.decode(Int.self, forKey: .status)
        type = try container.decodeIfPresent(String.self, forKey: .type) ?? "about:blank"
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        detail = try container.decodeIfPresent(String.self, forKey: .detail)
        code = try container.decodeIfPresent(ProblemCode.self, forKey: .code)
    }

    private enum CodingKeys: String, CodingKey {
        case type, title, status, detail, code
    }
}
