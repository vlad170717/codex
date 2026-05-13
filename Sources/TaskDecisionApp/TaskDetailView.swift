#if os(macOS)
import SwiftUI
import TaskDecisionCore

struct TaskDetailView: View {
    @EnvironmentObject private var model: AppModel

    let task: TaskItem

    @State private var title: String
    @State private var details: String
    @State private var status: TaskStatus
    @State private var decisionSummary = ""
    @State private var decisionRationale = ""

    init(task: TaskItem) {
        self.task = task
        _title = State(initialValue: task.title)
        _details = State(initialValue: task.details)
        _status = State(initialValue: task.status)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                taskEditor
                Divider()
                decisionForm
                Divider()
                decisionsTimeline
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(task.title)
        .toolbar {
            Button(role: .destructive) {
                model.deleteSelectedTask()
            } label: {
                Label("Удалить", systemImage: "trash")
            }
        }
    }

    private var taskEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Карточка задачи")
                .font(.title2.bold())

            TextField("Название задачи", text: $title)
                .font(.title3)

            Picker("Статус", selection: $status) {
                ForEach(TaskStatus.allCases) { status in
                    Text(status.title).tag(status)
                }
            }
            .pickerStyle(.segmented)

            TextField("Описание, вводные и ограничения", text: $details, axis: .vertical)
                .lineLimit(4...10)

            HStack {
                Button("Сохранить изменения") {
                    model.updateSelectedTask(title: title, details: details, status: status)
                }
                .buttonStyle(.borderedProminent)
                .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Text("Создана: \(task.createdAt.formatted(date: .abbreviated, time: .shortened))")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var decisionForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Принять и записать решение")
                .font(.title3.bold())

            TextField("Кратко: какое решение принято", text: $decisionSummary, axis: .vertical)
                .lineLimit(2...4)

            TextField("Почему так решили, альтернативы и условия пересмотра", text: $decisionRationale, axis: .vertical)
                .lineLimit(3...8)

            Button {
                model.addDecision(summary: decisionSummary, rationale: decisionRationale)
                if model.errorMessage == nil {
                    decisionSummary = ""
                    decisionRationale = ""
                    status = .decided
                }
            } label: {
                Label("Зафиксировать решение", systemImage: "checkmark.seal.fill")
            }
            .buttonStyle(.borderedProminent)
            .disabled(decisionSummary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var decisionsTimeline: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("История решений")
                .font(.title3.bold())

            if task.decisions.isEmpty {
                Text("По этой задаче еще не записано ни одного решения.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(task.decisions) { decision in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(decision.summary)
                            .font(.headline)
                        if !decision.rationale.isEmpty {
                            Text(decision.rationale)
                                .foregroundStyle(.primary)
                        }
                        Text(decision.acceptedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}
#endif
