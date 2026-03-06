import SwiftUI
import UIKit
import UniformTypeIdentifiers
import SwiftData

struct DocumentsTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var property: Property

    @State private var showFileImporter = false
    @State private var selectedCategory: DocumentCategory?
    @State private var showDeleteAlert = false
    @State private var documentToDelete: PropertyDocument?
    @State private var searchText = ""
    @State private var importError = ""
    @State private var showImportError = false

    // INFO-03: Only allow known UTTypes; skip unknown ones instead of falling back to .data
    private var importableTypes: [UTType] {
        var types: [UTType] = [.pdf, .plainText, .image, .spreadsheet, .presentation]
        if let t = UTType("com.microsoft.word.doc") { types.append(t) }
        if let t = UTType("org.openxmlformats.wordprocessingml.document") { types.append(t) }
        return types
    }

    var filteredDocuments: [PropertyDocument] {
        var docs = property.documents

        if let category = selectedCategory {
            docs = docs.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            docs = docs.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.notes.localizedCaseInsensitiveContains(searchText)
            }
        }

        return docs.sorted { $0.dateAdded > $1.dateAdded }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                // Category Filter
                Picker("Kategorie", selection: $selectedCategory) {
                    Text("Alle Kategorien")
                        .tag(nil as DocumentCategory?)
                    Divider()
                    ForEach(DocumentCategory.allCases) { category in
                        Label(category.rawValue, systemImage: category.icon)
                            .tag(category as DocumentCategory?)
                    }
                }
                .frame(width: 200)

                Spacer()

                TextField("Dokumente suchen…", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)

                Button {
                    showFileImporter = true
                } label: {
                    Label("Dokument hinzufügen", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)

            Divider()

            // Content
            if filteredDocuments.isEmpty {
                emptyState
            } else {
                documentList
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: importableTypes,
            allowsMultipleSelection: true
        ) { result in
            handleFileImport(result)
        }
        .alert("Dokument löschen?", isPresented: $showDeleteAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                if let doc = documentToDelete {
                    deleteDocument(doc)
                }
            }
        } message: {
            if let doc = documentToDelete {
                Text("Möchten Sie \"\(doc.name)\" wirklich löschen?")
            }
        }
        // MEDIUM-01 / LOW-04: Surface import and export errors to the user
        .alert("Fehler", isPresented: $showImportError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importError)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)

            Text("Keine Dokumente")
                .font(.title3)
                .foregroundStyle(.secondary)

            Text("Klicken Sie auf \"Dokument hinzufügen\", um Dateien zu importieren.")
                .font(.body)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)

            Button {
                showFileImporter = true
            } label: {
                Label("Dokument hinzufügen", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Document List

    private var documentList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(filteredDocuments) { document in
                    DocumentRowView(document: document) {
                        documentToDelete = document
                        showDeleteAlert = true
                    } onExport: {
                        exportDocument(document)
                    }
                }
            }
            .padding(20)
        }
    }

    // MARK: - Actions

    // MEDIUM-01: Proper error handling; MEDIUM-02: 50 MB file size limit
    private func handleFileImport(_ result: Result<[URL], Error>) {
        let urls: [URL]
        do {
            urls = try result.get()
        } catch {
            importError = "Import fehlgeschlagen: \(error.localizedDescription)"
            showImportError = true
            return
        }

        let maxBytes = 50 * 1024 * 1024
        var oversizedNames: [String] = []

        for url in urls {
            guard url.startAccessingSecurityScopedResource() else { continue }
            defer { url.stopAccessingSecurityScopedResource() }

            let fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            guard fileSize <= maxBytes else {
                oversizedNames.append(url.lastPathComponent)
                continue
            }

            do {
                let data = try Data(contentsOf: url)
                let doc = PropertyDocument(
                    name: url.deletingPathExtension().lastPathComponent,
                    fileData: data,
                    fileExtension: url.pathExtension
                )
                property.documents.append(doc)
            } catch {
                importError = "\"\(url.lastPathComponent)\" konnte nicht gelesen werden: \(error.localizedDescription)"
                showImportError = true
            }
        }

        if !oversizedNames.isEmpty {
            let names = oversizedNames.joined(separator: ", ")
            importError = "Folgende Dateien überschreiten das Limit von 50 MB und wurden nicht importiert: \(names)"
            showImportError = true
        }
    }

    private func deleteDocument(_ document: PropertyDocument) {
        property.documents.removeAll { $0.id == document.id }
        modelContext.delete(document)
    }

    // LOW-04: Surface export write errors to the user
    private func exportDocument(_ document: PropertyDocument) {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(document.name).\(document.fileExtension)")
        do {
            try document.fileData.write(to: tempURL)
            let activityVC = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                // For iPad popover support
                activityVC.popoverPresentationController?.sourceView = rootVC.view
                activityVC.popoverPresentationController?.sourceRect = CGRect(x: rootVC.view.bounds.midX, y: rootVC.view.bounds.midY, width: 0, height: 0)
                rootVC.present(activityVC, animated: true)
            }
        } catch {
            importError = "Export fehlgeschlagen: \(error.localizedDescription)"
            showImportError = true
        }
    }
}

// MARK: - Document Row

struct DocumentRowView: View {
    @Bindable var document: PropertyDocument
    var onDelete: () -> Void
    var onExport: () -> Void

    @State private var isEditing = false
    @State private var editedCategory: DocumentCategory = .other

    var body: some View {
        GroupBox {
            HStack(spacing: 12) {
                // File icon
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.accentColor.opacity(0.1))
                        .frame(width: 44, height: 44)

                    Image(systemName: document.iconName)
                        .font(.title3)
                        .foregroundStyle(.blue)
                }

                // Info
                VStack(alignment: .leading, spacing: 3) {
                    Text(document.name)
                        .font(.body)
                        .fontWeight(.medium)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        Label(document.category.rawValue, systemImage: document.category.icon)

                        Text("•")

                        Text(document.fileSizeFormatted)

                        Text("•")

                        Text(document.dateAdded.formatted(date: .abbreviated, time: .omitted))
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                // Category Picker
                Picker("", selection: $document.category) {
                    ForEach(DocumentCategory.allCases) { cat in
                        Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                    }
                }
                .frame(width: 140)
                .controlSize(.small)

                // Actions
                Button {
                    onExport()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .buttonStyle(.borderless)
                .help("Exportieren")

                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.red)
                .help("Löschen")
            }
        }
    }
}
