#if os(macOS)
import SwiftUI

@main
struct TaskDecisionBookApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup("Задачи и решения") {
            ContentView()
                .environmentObject(model)
                .frame(minWidth: 980, minHeight: 640)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Новая задача") {
                    model.addTask(title: "Новая задача", details: "")
                }
                .keyboardShortcut("n", modifiers: [.command])
            }
        }
    }
}
#else
@main
struct TaskDecisionBookCommandLinePlaceholder {
    static func main() {
        print("TaskDecisionBook is a macOS SwiftUI application. Build and run it on macOS.")
    }
}
#endif
