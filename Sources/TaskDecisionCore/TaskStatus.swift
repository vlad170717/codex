import Foundation

public enum TaskStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case planned
    case inProgress
    case waiting
    case decided
    case archived

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .planned: "Запланирована"
        case .inProgress: "В работе"
        case .waiting: "Ожидает"
        case .decided: "Решена"
        case .archived: "Архив"
        }
    }
}
