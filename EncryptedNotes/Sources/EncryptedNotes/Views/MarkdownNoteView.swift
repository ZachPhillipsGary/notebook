import SwiftUI
import MarkdownUI

struct MarkdownNoteView: View {
    @ObservedObject var note: Note
    @Binding var editMode: Bool

    @State private var editableTitle: String = ""
    @State private var editableContent: String = ""
    @FocusState private var isTitleFocused: Bool
    @FocusState private var isContentFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            if editMode {
                editView
            } else {
                previewView
            }
        }
        .onAppear {
            editableTitle = note.title
            editableContent = note.decryptedContent
        }
        .onChange(of: editMode) { _, newValue in
            if !newValue {
                saveChanges()
            }
        }
    }

    private var editView: some View {
        VStack(spacing: 0) {
            // Title editor
            TextField("Title", text: $editableTitle, axis: .vertical)
                .font(.title.bold())
                .focused($isTitleFocused)
                .padding()
                .background(Color(.systemBackground))

            Divider()

            // Content editor
            TextEditor(text: $editableContent)
                .font(.body)
                .focused($isContentFocused)
                .padding()
                .scrollContentBackground(.hidden)
                .background(Color(.systemBackground))
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                HStack {
                    Button {
                        insertMarkdown("**", "**")
                    } label: {
                        Image(systemName: "bold")
                    }

                    Button {
                        insertMarkdown("*", "*")
                    } label: {
                        Image(systemName: "italic")
                    }

                    Button {
                        insertMarkdown("# ", "")
                    } label: {
                        Image(systemName: "textformat.size.larger")
                    }

                    Button {
                        insertMarkdown("- ", "")
                    } label: {
                        Image(systemName: "list.bullet")
                    }

                    Button {
                        insertMarkdown("[ ] ", "")
                    } label: {
                        Image(systemName: "checkmark.square")
                    }

                    Button {
                        insertMarkdown("`", "`")
                    } label: {
                        Image(systemName: "chevron.left.forwardslash.chevron.right")
                    }

                    Spacer()

                    Button("Done") {
                        isContentFocused = false
                        isTitleFocused = false
                    }
                    .bold()
                }
            }
        }
    }

    private var previewView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(note.title)
                    .font(.title.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)

                Markdown(note.decryptedContent)
                    .markdownTheme(.gitHub)
                    .textSelection(.enabled)
            }
            .padding()
        }
    }

    private func insertMarkdown(_ prefix: String, _ suffix: String) {
        editableContent += prefix + suffix
    }

    private func saveChanges() {
        note.title = editableTitle.isEmpty ? "Untitled" : editableTitle
        note.decryptedContent = editableContent
        DataController.shared.save()
    }
}

#Preview {
    let note = Note.create(in: DataController.shared.container.viewContext)
    note.title = "Sample Note"
    note.decryptedContent = """
    # Welcome to Encrypted Notes

    This is a **markdown** note with *rich* formatting.

    ## Features
    - End-to-end encryption
    - Real-time sync
    - Markdown support
    - Canvas drawing

    ## Code
    ```swift
    let encrypted = true
    ```

    ## Tasks
    - [ ] Todo item
    - [x] Completed item
    """

    return NavigationStack {
        MarkdownNoteView(note: note, editMode: .constant(false))
    }
}
