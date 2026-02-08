import SwiftUI

@main
struct NotesApp: App {
    var body: some Scene {
        WindowGroup {
            NotesListView()
        }
    }
}

struct NotesListView: View {
    @StateObject private var store = NotesStore()
    @State private var searchText = ""
    @State private var showingCreateNote = false
    
    var body: some View {
        NavigationStack {
            Group {
                if store.isLoading {
                    ProgressView()
                } else if store.notes.isEmpty {
                    ContentUnavailableView(
                        "No Notes",
                        systemImage: "note.text",
                        description: Text("Create your first note to get started")
                    )
                } else {
                    notesList
                }
            }
            .navigationTitle("Notes")
            .searchable(text: $searchText)
            .onChange(of: searchText) { _, newValue in
                store.searchNotes(query: newValue)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreateNote = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateNote) {
                CreateNoteView(store: store)
            }
            .alert("Error", isPresented: .constant(store.notesError != nil)) {
                Button("OK") {
                    store.notesError = nil
                }
            } message: {
                if let error = store.notesError {
                    Text(errorMessage(for: error))
                }
            }
        }
    }
    
    private var notesList: some View {
        List {
            ForEach(store.notes, id: \.id) { note in
                NavigationLink {
                    NoteDetailView(note: note, store: store)
                } label: {
                    NoteRowView(note: note)
                }
            }
            .onDelete { indexSet in
                for index in indexSet {
                    store.deleteNote(id: store.notes[index].id)
                }
            }
        }
    }
    
    private func errorMessage(for error: NotesError) -> String {
        error.localizedDescription
    }
}

struct NoteRowView: View {
    let note: Note
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title)
                .font(.headline)
            
            if !note.content.isEmpty {
                Text(note.content)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            Text(note.formattedDate)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}

struct CreateNoteView: View {
    @Environment(\.dismiss) private var dismiss
    let store: NotesStore
    
    @State private var title = ""
    @State private var content = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                    TextField("Content", text: $content, axis: .vertical)
                        .lineLimit(5...10)
                }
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
                    Button("Save") {
                        store.createNote(title: title, content: content)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

struct NoteDetailView: View {
    let note: Note
    let store: NotesStore
    
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    @State private var editedTitle: String
    @State private var editedContent: String
    
    init(note: Note, store: NotesStore) {
        self.note = note
        self.store = store
        _editedTitle = State(initialValue: note.title)
        _editedContent = State(initialValue: note.content)
    }
    
    var body: some View {
        Form {
            Section {
                if isEditing {
                    TextField("Title", text: $editedTitle)
                    TextField("Content", text: $editedContent, axis: .vertical)
                        .lineLimit(5...20)
                } else {
                    Text(note.title)
                        .font(.title2)
                        .bold()
                    
                    if !note.content.isEmpty {
                        Text(note.content)
                            .padding(.top, 8)
                    }
                }
            }
            
            Section {
                LabeledContent("Created", value: formatDate(note.createdAt))
                LabeledContent("Updated", value: formatDate(note.updatedAt))
            }
        }
        .navigationTitle(isEditing ? "Edit Note" : "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                if isEditing {
                    Button("Done") {
                        saveChanges()
                    }
                    .disabled(editedTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                } else {
                    Button("Edit") {
                        isEditing = true
                    }
                }
            }
            
            if isEditing {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        editedTitle = note.title
                        editedContent = note.content
                        isEditing = false
                    }
                }
            }
        }
    }
    
    private func saveChanges() {
        let titleChanged = editedTitle != note.title
        let contentChanged = editedContent != note.content
        
        if titleChanged || contentChanged {
            store.updateNote(
                id: note.id,
                title: titleChanged ? editedTitle : nil,
                content: contentChanged ? editedContent : nil
            )
        }
        isEditing = false
    }
    
    private func formatDate(_ timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    NotesListView()
}
