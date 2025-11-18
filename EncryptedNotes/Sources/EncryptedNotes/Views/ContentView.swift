import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var syncManager: CloudKitSyncManager

    @State private var selectedNote: Note?
    @State private var columnVisibility = NavigationSplitViewVisibility.all

    var body: some View {
        #if os(macOS)
        NavigationSplitView(columnVisibility: $columnVisibility) {
            NoteListView(selectedNote: $selectedNote)
                .frame(minWidth: 250)
        } detail: {
            if let note = selectedNote {
                NoteDetailView(note: note)
            } else {
                Text("Select a note")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationSplitViewStyle(.balanced)
        #else
        NavigationStack {
            NoteListView(selectedNote: $selectedNote)
        }
        #endif
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, DataController.shared.container.viewContext)
        .environmentObject(CloudKitSyncManager.shared)
}
