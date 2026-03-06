import SwiftUI
import LocalAuthentication

struct AppLockView: View {
    let onUnlock: () -> Void

    @State private var authError: String?
    @State private var isAuthenticating = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                Text("Immobilien-Verwaltung")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Bitte authentifizieren Sie sich, um fortzufahren.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if let error = authError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Button {
                authenticate()
            } label: {
                Label(isAuthenticating ? "Wird geprüft…" : "Entsperren", systemImage: "lock.open.fill")
                    .frame(minWidth: 160)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(isAuthenticating)

            Spacer()
        }
        .padding()
        .onAppear {
            authenticate()
        }
    }

    private func authenticate() {
        let context = LAContext()
        var policyError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &policyError) else {
            authError = policyError?.localizedDescription
                ?? "Authentifizierung auf diesem Gerät nicht verfügbar."
            return
        }

        isAuthenticating = true
        authError = nil

        context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "Zugriff auf Ihre Immobiliendaten freischalten"
        ) { success, evalError in
            DispatchQueue.main.async {
                isAuthenticating = false
                if success {
                    onUnlock()
                } else {
                    authError = evalError?.localizedDescription
                        ?? "Authentifizierung fehlgeschlagen."
                }
            }
        }
    }
}
