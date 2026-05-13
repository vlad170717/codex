import Foundation

public struct Decision: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var summary: String
    public var rationale: String
    public var acceptedAt: Date

    public init(
        id: UUID = UUID(),
        summary: String,
        rationale: String = "",
        acceptedAt: Date = Date()
    ) {
        self.id = id
        self.summary = summary
        self.rationale = rationale
        self.acceptedAt = acceptedAt
    }
}
