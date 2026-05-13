import Foundation
import Testing
@testable import TaskDecisionCore

@Suite("TaskDatabase")
struct TaskDatabaseTests {
    @Test("adds tasks and persists them to disk")
    func addTaskPersistsToDisk() throws {
        let url = temporaryDatabaseURL()
        let database = try TaskDatabase(fileURL: url)

        let task = try database.addTask(title: "  Согласовать бюджет  ", details: "Обсудить лимиты")

        #expect(task.title == "Согласовать бюджет")
        #expect(database.tasks.count == 1)

        let reloaded = try TaskDatabase(fileURL: url)
        #expect(reloaded.tasks.map(\.id) == database.tasks.map(\.id))
        #expect(reloaded.tasks.first?.title == "Согласовать бюджет")
        #expect(reloaded.tasks.first?.details == "Обсудить лимиты")
    }

    @Test("records decisions and marks the task as decided")
    func addDecisionUpdatesTask() throws {
        let database = try TaskDatabase(fileURL: temporaryDatabaseURL())
        let task = try database.addTask(title: "Выбрать подрядчика")

        let decision = try database.addDecision(
            taskID: task.id,
            summary: "Работаем с командой A",
            rationale: "Лучшие сроки и понятная смета"
        )

        let updatedTask = try #require(database.tasks.first)
        #expect(updatedTask.status == .decided)
        #expect(updatedTask.decisions == [decision])
        #expect(updatedTask.decisions.first?.rationale == "Лучшие сроки и понятная смета")
    }

    @Test("rejects empty task titles and decision summaries")
    func validationRejectsEmptyInput() throws {
        let database = try TaskDatabase(fileURL: temporaryDatabaseURL())

        #expect(throws: TaskDatabaseError.emptyTaskTitle) {
            try database.addTask(title: "   ")
        }

        let task = try database.addTask(title: "Подготовить план")
        #expect(throws: TaskDatabaseError.emptyDecisionSummary) {
            try database.addDecision(taskID: task.id, summary: "\n")
        }
    }

    private func temporaryDatabaseURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
            .appendingPathComponent("task-decisions.json")
    }
}
