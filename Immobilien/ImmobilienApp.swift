import SwiftUI
import SwiftData

@main
struct ImmobilienApp: App {
    @State private var isAuthenticated = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            if isAuthenticated {
                ContentView()
            } else {
                AppLockView {
                    isAuthenticated = true
                }
            }
        }
        .onChange(of: scenePhase) {
            if scenePhase == .background {
                isAuthenticated = false
            }
        }
        .modelContainer(for: [
            Property.self,
            PropertyDocument.self,
            PropertyPhoto.self,
            OilLevelEntry.self,
            PropertyContact.self,
            PropertyExpense.self,
            PropertyReminder.self
        ], isUndoEnabled: true)
    }
}
