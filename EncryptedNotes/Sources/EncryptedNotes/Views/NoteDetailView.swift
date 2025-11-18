import SwiftUI

struct NoteDetailView: View {
    @ObservedObject var note: Note
    @State private var editMode = false

    var body: some View {
        Group {
            if note.noteType == "markdown" {
                MarkdownNoteView(note: note, editMode: $editMode)
            } else {
                CanvasNoteView(note: note)
            }
        }
        .navigationTitle(note.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItemGroup {
                if note.noteType == "markdown" {
                    Button {
                        editMode.toggle()
                    } label: {
                        Label(editMode ? "Preview" : "Edit", systemImage: editMode ? "eye" : "pencil")
                    }
                }

                Button {
                    note.isFavorite.toggle()
                    DataController.shared.save()
                } label: {
                    Label("Favorite", systemImage: note.isFavorite ? "star.fill" : "star")
                }
            }
        }
    }
}
