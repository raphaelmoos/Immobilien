import SwiftUI
import SwiftData

@main
struct ImmobilienApp: App {
    @State private var isAuthenticated = false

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
