import SwiftUI
import CoreData

struct NoteListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var syncManager: CloudKitSyncManager

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.modifiedAt, ascending: false)],
        animation: .default)
    private var notes: FetchedResults<Note>

    @Binding var selectedNote: Note?
    @State private var searchText = ""
    @State private var showingNewNoteSheet = false
    @State private var newNoteType: NoteType = .markdown

    enum NoteType: String, CaseIterable {
        case markdown = "Markdown"
        case canvas = "Canvas"
    }

    var filteredNotes: [Note] {
        if searchText.isEmpty {
            return Array(notes)
        }
        return notes.filter { note in
            note.title.localizedCaseInsensitiveContains(searchText) ||
            note.decryptedContent.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List(selection: $selectedNote) {
            Section {
                ForEach(filteredNotes) { note in
                    NoteRowView(note: note)
                        .tag(note)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                deleteNote(note)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                toggleFavorite(note)
                            } label: {
                                Label(note.isFavorite ? "Unfavorite" : "Favorite",
                                      systemImage: note.isFavorite ? "star.slash" : "star")
                            }
                            .tint(.yellow)
                        }
                        #if os(macOS)
                        .contextMenu {
                            Button {
                                toggleFavorite(note)
                            } label: {
                                Label(note.isFavorite ? "Unfavorite" : "Favorite",
                                      systemImage: note.isFavorite ? "star.slash" : "star.fill")
                            }

                            Divider()

                            Button(role: .destructive) {
                                deleteNote(note)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        #endif
                }
            } header: {
                HStack {
                    Text("\(notes.count) Notes")
                    Spacer()
                    if syncManager.isSyncing {
                        ProgressView()
                            .scaleEffect(0.7)
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search notes")
        .navigationTitle("Notes")
        .toolbar {
            ToolbarItemGroup {
                Button {
                    showingNewNoteSheet = true
                } label: {
                    Label("New Note", systemImage: "square.and.pencil")
                }

                Button {
                    syncManager.syncNow()
                } label: {
                    Label("Sync", systemImage: "arrow.triangle.2.circlepath")
                }
                .disabled(syncManager.isSyncing)
            }
        }
        .sheet(isPresented: $showingNewNoteSheet) {
            NewNoteSheet(noteType: $newNoteType, onCreate: { type in
                createNote(type: type)
                showingNewNoteSheet = false
            })
        }
        .onReceive(NotificationCenter.default.publisher(for: .createNewNote)) { _ in
            createNote(type: .markdown)
        }
    }

    private func createNote(type: NoteType) {
        let note = Note.create(in: viewContext, type: type.rawValue.lowercased())
        DataController.shared.save()
        selectedNote = note
    }

    private func deleteNote(_ note: Note) {
        viewContext.delete(note)
        DataController.shared.save()
    }

    private func toggleFavorite(_ note: Note) {
        note.isFavorite.toggle()
        DataController.shared.save()
    }
}

struct NoteRowView: View {
    @ObservedObject var note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(note.title)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                if note.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                }

                Image(systemName: note.noteType == "canvas" ? "scribble" : "text.alignleft")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }

            Text(note.decryptedContent)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Text(note.modifiedAt, format: .relative(presentation: .named))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}

struct NewNoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var noteType: NoteListView.NoteType
    let onCreate: (NoteListView.NoteType) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Picker("Note Type", selection: $noteType) {
                    ForEach(NoteListView.NoteType.allCases, id: \.self) { type in
                        Label(type.rawValue, systemImage: type == .markdown ? "text.alignleft" : "scribble")
                            .tag(type)
                    }
                }
                .pickerStyle(.inline)
            }
            .navigationTitle("New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(noteType)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    NavigationStack {
        NoteListView(selectedNote: .constant(nil))
            .environment(\.managedObjectContext, DataController.shared.container.viewContext)
            .environmentObject(CloudKitSyncManager.shared)
    }
}
