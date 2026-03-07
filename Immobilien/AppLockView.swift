import SwiftUI
import LocalAuthentication

struct AppLockView: View {
    let onUnlock: () -> Void

    @State private var authError: String?
    @State private var isAuthenticating = false
    @State private var biometryType: LABiometryType = .none

    private var biometryIcon: String {
        switch biometryType {
        case .faceID:   return "faceid"
        case .touchID:  return "touchid"
        default:        return "lock.fill"
        }
    }

    private var biometryLabel: String {
        switch biometryType {
        case .faceID:   return "Mit Face ID entsperren"
        case .touchID:  return "Mit Touch ID entsperren"
        default:        return "Entsperren"
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: biometryIcon)
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse, isActive: isAuthenticating)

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
                Label(isAuthenticating ? "Wird geprüft…" : biometryLabel,
                      systemImage: isAuthenticating ? "ellipsis" : biometryIcon)
                    .frame(minWidth: 220)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(isAuthenticating)

            Spacer()
        }
        .padding()
        .onAppear {
            detectBiometry()
            authenticate()
        }
    }

    private func detectBiometry() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometryType = context.biometryType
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
