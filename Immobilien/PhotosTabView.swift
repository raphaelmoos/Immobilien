import SwiftUI
import UIKit
import SwiftData
import UniformTypeIdentifiers

struct PhotosTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var property: Property
    
    @State private var showFileImporter = false
    @State private var selectedCategory: PhotoCategory?
    @State private var selectedPhoto: PropertyPhoto?
    @State private var showDeleteAlert = false
    @State private var photoToDelete: PropertyPhoto?
    @State private var columnCount: Double = 4
    
    var filteredPhotos: [PropertyPhoto] {
        var photos = property.photos
        if let category = selectedCategory {
            photos = photos.filter { $0.category == category }
        }
        return photos.sorted { $0.dateAdded > $1.dateAdded }
    }
    
    var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 8), count: Int(columnCount))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack(spacing: 10) {
                Picker("Kategorie", selection: $selectedCategory) {
                    Text("Alle Kategorien")
                        .tag(nil as PhotoCategory?)
                    Divider()
                    ForEach(PhotoCategory.allCases) { category in
                        Label(category.rawValue, systemImage: category.icon)
                            .tag(category as PhotoCategory?)
                    }
                }
                .pickerStyle(.menu)

                Spacer()

                Label("\(filteredPhotos.count)", systemImage: "photo")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 4) {
                    Image(systemName: "square.grid.2x2")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    Slider(value: $columnCount, in: 2...6, step: 1)
                        .frame(width: 72)
                    Image(systemName: "square.grid.3x3")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }

                Button {
                    showFileImporter = true
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)
            
            Divider()
            
            // Content
            if filteredPhotos.isEmpty {
                emptyState
            } else {
                photoGrid
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.image],
            allowsMultipleSelection: true
        ) { result in
            handleFileImport(result)
        }
        .sheet(item: $selectedPhoto) { photo in
            PhotoDetailSheet(photo: photo, property: property) {
                photoToDelete = photo
                showDeleteAlert = true
                selectedPhoto = nil
            }
        }
        .alert("Foto löschen?", isPresented: $showDeleteAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                if let photo = photoToDelete {
                    deletePhoto(photo)
                }
            }
        } message: {
            Text("Möchten Sie dieses Foto wirklich löschen?")
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            
            Text("Keine Fotos")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            Text("Fügen Sie Fotos Ihrer Immobilie hinzu.")
                .font(.body)
                .foregroundStyle(.tertiary)
            
            Button {
                showFileImporter = true
            } label: {
                Label("Fotos hinzufügen", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Photo Grid
    
    private var photoGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(filteredPhotos) { photo in
                    PhotoThumbnailView(photo: photo)
                        .onTapGesture {
                            selectedPhoto = photo
                        }
                        .contextMenu {
                            Button {
                                selectedPhoto = photo
                            } label: {
                                Label("Anzeigen", systemImage: "eye")
                            }
                            
                            Divider()
                            
                            Menu("Kategorie") {
                                ForEach(PhotoCategory.allCases) { cat in
                                    Button {
                                        photo.category = cat
                                    } label: {
                                        Label(cat.rawValue, systemImage: cat.icon)
                                    }
                                }
                            }
                            
                            Divider()
                            
                            Button(role: .destructive) {
                                photoToDelete = photo
                                showDeleteAlert = true
                            } label: {
                                Label("Löschen", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(20)
        }
    }
    
    // MARK: - Actions
    
    private func handleFileImport(_ result: Result<[URL], Error>) {
        guard let urls = try? result.get() else { return }
        
        for url in urls {
            guard url.startAccessingSecurityScopedResource() else { continue }
            defer { url.stopAccessingSecurityScopedResource() }
            
            if let data = try? Data(contentsOf: url) {
                let photo = PropertyPhoto(imageData: data)
                property.photos.append(photo)
            }
        }
    }
    
    private func deletePhoto(_ photo: PropertyPhoto) {
        property.photos.removeAll { $0.id == photo.id }
        modelContext.delete(photo)
    }
}

// MARK: - Photo Thumbnail

struct PhotoThumbnailView: View {
    let photo: PropertyPhoto
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let uiImage = UIImage(data: photo.imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(1, contentMode: .fill)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.tertiary)
                    }
            }
            
            // Category badge – only for non-general categories
            if photo.category != .general {
                HStack(spacing: 4) {
                    Image(systemName: photo.category.icon)
                        .font(.system(size: 9))
                    Text(photo.category.rawValue)
                        .font(.system(size: 9, weight: .medium))
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .padding(6)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
    }
}

// MARK: - Photo Detail Sheet

struct PhotoDetailSheet: View {
    @Bindable var photo: PropertyPhoto
    let property: Property
    var onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Image
                if let uiImage = UIImage(data: photo.imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(uiColor: .secondarySystemBackground))
                }

                Divider()

                // Caption + Date
                VStack(alignment: .leading, spacing: 4) {
                    TextField("Bildunterschrift hinzufügen…", text: $photo.caption)
                        .textFieldStyle(.roundedBorder)
                    Text(photo.dateAdded.formatted(date: .long, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(.bar)
            }
            .navigationTitle(photo.caption.isEmpty ? "Foto" : photo.caption)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    Picker("Kategorie", selection: $photo.category) {
                        ForEach(PhotoCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }
                ToolbarItem(placement: .destructiveAction) {
                    Button {
                        onDelete()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .foregroundStyle(.red)
                }
            }
        }
    }
}
