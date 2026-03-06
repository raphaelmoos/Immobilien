import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettingsView()
                .tabItem {
                    Label("Allgemein", systemImage: "gear")
                }
            
            AboutView()
                .tabItem {
                    Label("Info", systemImage: "info.circle")
                }
        }

    }
}

struct GeneralSettingsView: View {
    @AppStorage("defaultTankCapacity") private var defaultTankCapacity = 3000.0
    @AppStorage("oilWarningThreshold") private var oilWarningThreshold = 20.0
    
    var body: some View {
        Form {
            Section("Ölstand-Einstellungen") {
                HStack {
                    Text("Standard-Tankkapazität (Liter)")
                    Spacer()
                    TextField("", value: $defaultTankCapacity, format: .number)
                        .frame(width: 80)
                        .textFieldStyle(.roundedBorder)
                }
                
                HStack {
                    Text("Warnschwelle (%)")
                    Spacer()
                    TextField("", value: $oilWarningThreshold, format: .number)
                        .frame(width: 80)
                        .textFieldStyle(.roundedBorder)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "house.lodge.fill")
                .font(.system(size: 48))
                .foregroundStyle(.blue.gradient)
            
            Text("ImmobilienVerwalter")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Version 1.0")
                .font(.body)
                .foregroundStyle(.secondary)
            
            Text("Verwalten Sie Ihre Immobilien, Dokumente, Fotos, Ölstände und Kontakte an einem Ort.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
