#if os(macOS)
import SwiftUI
import TaskDecisionCore

struct ContentView: View {
    @EnvironmentObject private var model: AppModel
    @State private var newTaskTitle = ""
    @State private var newTaskDetails = ""

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 12) {
                newTaskForm
                taskList
            }
            .padding()
            .navigationTitle("Задачи")
        } detail: {
            if let task = model.selectedTask {
                TaskDetailView(task: task)
                    .id(task.id)
            } else {
                ContentUnavailableView(
                    "Нет задач",
                    systemImage: "checklist",
                    description: Text("Добавьте первую задачу и фиксируйте принятые по ней решения.")
                )
            }
        }
        .alert("Не удалось сохранить", isPresented: errorBinding) {
            Button("OK", role: .cancel) { model.errorMessage = nil }
        } message: {
            Text(model.errorMessage ?? "Неизвестная ошибка")
        }
    }

    private var newTaskForm: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Новая задача")
                .font(.headline)
            TextField("Название", text: $newTaskTitle)
            TextField("Контекст или описание", text: $newTaskDetails, axis: .vertical)
                .lineLimit(2...4)
            Button {
                model.addTask(title: newTaskTitle, details: newTaskDetails)
                if model.errorMessage == nil {
                    newTaskTitle = ""
                    newTaskDetails = ""
                }
            } label: {
                Label("Добавить", systemImage: "plus.circle.fill")
            }
            .buttonStyle(.borderedProminent)
            .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var taskList: some View {
        List(selection: $model.selectedTaskID) {
            ForEach(model.tasks) { task in
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .lineLimit(2)
                    HStack {
                        Text(task.status.title)
                        Spacer()
                        Text("Решений: \(task.decisions.count)")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .tag(task.id)
                .padding(.vertical, 4)
            }
        }
        .overlay {
            if model.tasks.isEmpty {
                Text("Список пока пуст")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { model.errorMessage != nil },
            set: { if !$0 { model.errorMessage = nil } }
        )
    }
}
#endif
