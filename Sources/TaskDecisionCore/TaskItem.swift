import Foundation

public struct TaskItem: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var details: String
    public var status: TaskStatus
    public var createdAt: Date
    public var updatedAt: Date
    public var decisions: [Decision]

    public init(
        id: UUID = UUID(),
        title: String,
        details: String = "",
        status: TaskStatus = .planned,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        decisions: [Decision] = []
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.decisions = decisions
    }
}
