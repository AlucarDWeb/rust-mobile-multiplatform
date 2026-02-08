import Foundation
import Combine

@MainActor
final class NotesStore: ObservableObject {
    @Published private(set) var notes: [Note] = []
    @Published private(set) var isLoading = false
    @Published var notesError: NotesError?

    private let manager: NotesManager

    init(manager: NotesManager? = nil) {
        self.manager = manager ?? NotesManager()
        loadNotes()
    }

    func loadNotes() {
        isLoading = true

        Task {
            do {
                notes = try await manager.listNotes()
                notesError = nil
            } catch let err as NotesError {
                notesError = err
            }
            isLoading = false
        }
    }

    func createNote(title: String, content: String) {
        Task {
            do {
                let input = CreateNoteInput(title: title, content: content)
                let newNote = try await manager.createNote(input: input)
                notes.insert(newNote, at: 0)
                notesError = nil
            } catch let err as NotesError {
                notesError = err
            }
        }
    }

    func updateNote(id: String, title: String?, content: String?) {
        Task {
            do {
                let input = UpdateNoteInput(title: title, content: content)
                let updatedNote = try await manager.updateNote(id: id, input: input)

                if let index = notes.firstIndex(where: { $0.id == id }) {
                    notes[index] = updatedNote
                    notes.sort { $0.updatedAt > $1.updatedAt }
                }
                notesError = nil
            } catch let err as NotesError {
                notesError = err
            }
        }
    }

    func deleteNote(id: String) {
        Task {
            do {
                try await manager.deleteNote(id: id)
                notes.removeAll { $0.id == id }
                notesError = nil
            } catch let err as NotesError {
                notesError = err
            }
        }
    }

    func searchNotes(query: String) {
        guard !query.isEmpty else {
            loadNotes()
            return
        }

        Task {
            do {
                notes = try await manager.searchNotes(query: query)
                notesError = nil
            } catch let err as NotesError {
                notesError = err
            }
        }
    }
}

extension Note {
    var formattedDate: String {
        let date = Date(timeIntervalSince1970: TimeInterval(updatedAt))
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
