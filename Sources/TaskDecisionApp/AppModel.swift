#if os(macOS)
import Combine
import Foundation
import TaskDecisionCore

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var tasks: [TaskItem] = []
    @Published var selectedTaskID: TaskItem.ID?
    @Published var errorMessage: String?

    private let database: TaskDatabase

    var selectedTask: TaskItem? {
        guard let selectedTaskID else { return tasks.first }
        return tasks.first { $0.id == selectedTaskID }
    }

    init() {
        do {
            database = try TaskDatabase(fileURL: TaskDatabase.defaultDatabaseURL())
            tasks = database.tasks
            selectedTaskID = tasks.first?.id
        } catch {
            fatalError("Не удалось открыть локальную базу задач: \(error.localizedDescription)")
        }
    }

    func addTask(title: String, details: String) {
        performDatabaseChange {
            let task = try database.addTask(title: title, details: details)
            selectedTaskID = task.id
        }
    }

    func updateSelectedTask(title: String, details: String, status: TaskStatus) {
        guard let task = selectedTask else { return }
        performDatabaseChange {
            _ = try database.updateTask(id: task.id, title: title, details: details, status: status)
        }
    }

    func addDecision(summary: String, rationale: String) {
        guard let task = selectedTask else { return }
        performDatabaseChange {
            _ = try database.addDecision(taskID: task.id, summary: summary, rationale: rationale)
        }
    }

    func deleteSelectedTask() {
        guard let task = selectedTask else { return }
        performDatabaseChange {
            try database.deleteTask(id: task.id)
            selectedTaskID = database.tasks.first?.id
        }
    }

    private func performDatabaseChange(_ change: () throws -> Void) {
        do {
            try change()
            tasks = database.tasks
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
#endif
