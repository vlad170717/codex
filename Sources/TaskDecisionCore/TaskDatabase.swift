import Foundation

public enum TaskDatabaseError: LocalizedError, Equatable {
    case emptyTaskTitle
    case emptyDecisionSummary
    case taskNotFound(UUID)

    public var errorDescription: String? {
        switch self {
        case .emptyTaskTitle:
            "Введите название задачи."
        case .emptyDecisionSummary:
            "Введите текст принятого решения."
        case let .taskNotFound(id):
            "Задача с идентификатором \(id.uuidString) не найдена."
        }
    }
}

public final class TaskDatabase: @unchecked Sendable {
    public private(set) var tasks: [TaskItem]
    public let fileURL: URL

    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let fileManager: FileManager

    public init(fileURL: URL, fileManager: FileManager = .default) throws {
        self.fileURL = fileURL
        self.fileManager = fileManager
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        self.tasks = []
        try load()
    }

    public static func defaultDatabaseURL(
        appName: String = "TaskDecisionBook",
        fileManager: FileManager = .default
    ) throws -> URL {
        let baseURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        return baseURL
            .appendingPathComponent(appName, isDirectory: true)
            .appendingPathComponent("task-decisions.json", isDirectory: false)
    }

    public func reload() throws {
        try load()
    }

    @discardableResult
    public func addTask(title: String, details: String = "") throws -> TaskItem {
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else { throw TaskDatabaseError.emptyTaskTitle }

        let now = Date()
        let task = TaskItem(
            title: normalizedTitle,
            details: details.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: now,
            updatedAt: now
        )
        tasks.insert(task, at: 0)
        try save()
        return task
    }

    @discardableResult
    public func updateTask(
        id: UUID,
        title: String,
        details: String,
        status: TaskStatus
    ) throws -> TaskItem {
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else { throw TaskDatabaseError.emptyTaskTitle }
        guard let index = tasks.firstIndex(where: { $0.id == id }) else {
            throw TaskDatabaseError.taskNotFound(id)
        }

        tasks[index].title = normalizedTitle
        tasks[index].details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        tasks[index].status = status
        tasks[index].updatedAt = Date()
        try save()
        return tasks[index]
    }

    @discardableResult
    public func addDecision(
        taskID: UUID,
        summary: String,
        rationale: String = ""
    ) throws -> Decision {
        let normalizedSummary = summary.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedSummary.isEmpty else { throw TaskDatabaseError.emptyDecisionSummary }
        guard let index = tasks.firstIndex(where: { $0.id == taskID }) else {
            throw TaskDatabaseError.taskNotFound(taskID)
        }

        let decision = Decision(
            summary: normalizedSummary,
            rationale: rationale.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        tasks[index].decisions.insert(decision, at: 0)
        tasks[index].status = .decided
        tasks[index].updatedAt = decision.acceptedAt
        try save()
        return decision
    }

    public func deleteTask(id: UUID) throws {
        let originalCount = tasks.count
        tasks.removeAll { $0.id == id }
        guard tasks.count != originalCount else { throw TaskDatabaseError.taskNotFound(id) }
        try save()
    }

    public func save() throws {
        try fileManager.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try encoder.encode(tasks)
        try data.write(to: fileURL, options: [.atomic])
    }

    private func load() throws {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            tasks = []
            return
        }
        let data = try Data(contentsOf: fileURL)
        tasks = try decoder.decode([TaskItem].self, from: data)
            .sorted { $0.updatedAt > $1.updatedAt }
    }
}
