import SwiftUI
import PencilKit

struct CanvasNoteView: View {
    @ObservedObject var note: Note
    @State private var canvasView = PKCanvasView()
    @State private var toolPicker = PKToolPicker()
    @State private var editableTitle: String = ""
    @FocusState private var isTitleFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Title editor
            TextField("Title", text: $editableTitle, axis: .vertical)
                .font(.title.bold())
                .focused($isTitleFocused)
                .padding()
                .background(Color(.systemBackground))
                .onChange(of: editableTitle) { _, newValue in
                    note.title = newValue.isEmpty ? "Untitled Canvas" : newValue
                    DataController.shared.save()
                }

            Divider()

            // Canvas
            CanvasViewRepresentable(canvasView: $canvasView, toolPicker: $toolPicker, note: note)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            editableTitle = note.title
            loadDrawing()
            setupToolPicker()
        }
        .onDisappear {
            saveDrawing()
        }
        .toolbar {
            ToolbarItemGroup {
                Button {
                    canvasView.drawing = PKDrawing()
                } label: {
                    Label("Clear", systemImage: "trash")
                }

                #if os(iOS)
                Button {
                    toolPicker.setVisible(!toolPicker.isVisible, forFirstResponder: canvasView)
                } label: {
                    Label("Tools", systemImage: "pencil.tip.crop.circle")
                }
                #endif
            }
        }
    }

    private func setupToolPicker() {
        #if os(iOS)
        canvasView.drawingPolicy = .anyInput
        toolPicker.setVisible(true, forFirstResponder: canvasView)
        toolPicker.addObserver(canvasView)
        canvasView.becomeFirstResponder()
        #endif
    }

    private func loadDrawing() {
        if let drawingData = note.decryptedDrawingData {
            do {
                canvasView.drawing = try PKDrawing(data: drawingData)
            } catch {
                print("Failed to load drawing: \(error)")
            }
        }
    }

    private func saveDrawing() {
        note.decryptedDrawingData = canvasView.drawing.dataRepresentation()
        DataController.shared.save()
    }
}

#if os(iOS)
struct CanvasViewRepresentable: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    @Binding var toolPicker: PKToolPicker
    let note: Note

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.delegate = context.coordinator
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = .systemBackground

        // Enable Apple Pencil interactions
        if #available(iOS 14.0, *) {
            canvasView.drawingPolicy = .pencilOnly
        }

        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        // Update if needed
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasViewRepresentable

        init(_ parent: CanvasViewRepresentable) {
            self.parent = parent
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            // Auto-save on drawing change (debounced in production)
            parent.note.decryptedDrawingData = canvasView.drawing.dataRepresentation()
            DataController.shared.save()
        }
    }
}
#elseif os(macOS)
struct CanvasViewRepresentable: NSViewRepresentable {
    @Binding var canvasView: PKCanvasView
    @Binding var toolPicker: PKToolPicker
    let note: Note

    func makeNSView(context: Context) -> PKCanvasView {
        canvasView.delegate = context.coordinator
        canvasView.drawingPolicy = .anyInput

        return canvasView
    }

    func updateNSView(_ nsView: PKCanvasView, context: Context) {
        // Update if needed
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasViewRepresentable

        init(_ parent: CanvasViewRepresentable) {
            self.parent = parent
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            // Auto-save on drawing change
            parent.note.decryptedDrawingData = canvasView.drawing.dataRepresentation()
            DataController.shared.save()
        }
    }
}
#endif

#Preview {
    let note = Note.create(in: DataController.shared.container.viewContext, type: "canvas")
    note.title = "My Drawing"

    return NavigationStack {
        CanvasNoteView(note: note)
    }
}
