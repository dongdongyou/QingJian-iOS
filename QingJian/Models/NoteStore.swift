import Foundation
import Combine

/// A note that was just removed and can still be restored within 5 seconds.
struct PendingDeletion: Identifiable {
    let id = UUID()
    let note: Note
    let originalIndex: Int
}

@MainActor
final class NoteStore: ObservableObject {

    @Published var notes: [Note] = []
    @Published var category: String = "全部"
    @Published var query: String = ""

    /// `nil` means the editor is composing a brand-new draft.
    @Published var editingID: UUID?
    @Published var draftTitle: String = ""
    @Published var draftBody: String = ""
    @Published var draftCategory: String = "灵感"
    @Published var pendingDeletion: PendingDeletion?

    let categories = ["全部", "灵感", "工作", "生活"]
    /// Categories a note can actually be filed under (everything except the "全部" filter).
    let noteCategories = ["灵感", "工作", "生活"]
    let tagsCount = 4
    let streakDays = 12

    private let saveURL: URL
    private var clearPendingTask: Task<Void, Never>?

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let folder = base.appendingPathComponent("QingJian", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        saveURL = folder.appendingPathComponent("notes.json")
        load()
    }

    // MARK: - Derived state

    var editingNote: Note? {
        guard let id = editingID else { return nil }
        return notes.first { $0.id == id }
    }

    /// Suggestions shown under the search field (respects the active category).
    func filteredNotes() -> [Note] {
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return notes.filter { note in
            let inCategory = category == "全部" || note.category == category
            let matches = keyword.isEmpty || note.searchableText.lowercased().contains(keyword)
            return inCategory && matches
        }
    }

    // MARK: - Navigation / editing

    func open(_ note: Note) {
        editingID = note.id
    }

    func startNew() {
        editingID = nil
        draftTitle = ""
        draftBody = ""
        draftCategory = "灵感"
    }

    /// Called when leaving the editor: new drafts get saved, existing notes are already persisted.
    func finishEditing() {
        if editingID == nil {
            commitDraft()
        }
    }

    func commitDraft() {
        let title = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let body = draftBody.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty || !body.isEmpty else {
            draftTitle = ""
            draftBody = ""
            editingID = nil
            return
        }
        var blocks: [NoteBlock] = []
        if !body.isEmpty {
            blocks.append(NoteBlock(kind: .paragraph, text: body))
        }
        let category = noteCategories.contains(draftCategory) ? draftCategory : "灵感"
        let note = Note(
            title: title.isEmpty ? "未命名笔记" : title,
            category: category,
            isPinned: false,
            createdAt: Date(),
            blocks: blocks
        )
        notes.insert(note, at: 0)
        draftTitle = ""
        draftBody = ""
        draftCategory = "灵感"
        editingID = nil
        persist()
    }

    func updateCategory(noteID: UUID, to category: String) {
        guard noteCategories.contains(category),
              let index = notes.firstIndex(where: { $0.id == noteID }) else { return }
        guard notes[index].category != category else { return }
        notes[index].category = category
        persist()
    }

    func updateTitle(noteID: UUID, to title: String) {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return }
        guard notes[index].title != title else { return }
        notes[index].title = title
        persist()
    }

    func delete(noteID: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return }
        let removed = notes.remove(at: index)
        if editingID == noteID { editingID = nil }
        persist()
        // Keep the removed note around for 5 seconds so the toast can restore it.
        let pending = PendingDeletion(note: removed, originalIndex: index)
        pendingDeletion = pending
        schedulePendingClear(for: pending.id)
    }

    func undoDelete() {
        guard let pending = pendingDeletion else { return }
        clearPendingTask?.cancel()
        clearPendingTask = nil
        let index = min(max(pending.originalIndex, 0), notes.count)
        notes.insert(pending.note, at: index)
        pendingDeletion = nil
        persist()
    }

    private func schedulePendingClear(for id: UUID) {
        clearPendingTask?.cancel()
        clearPendingTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            guard !Task.isCancelled, let self else { return }
            if self.pendingDeletion?.id == id {
                self.pendingDeletion = nil
            }
        }
    }

    func toggleTodo(noteID: UUID, blockID: UUID, itemID: UUID) {
        guard let nIndex = notes.firstIndex(where: { $0.id == noteID }),
              let bIndex = notes[nIndex].blocks.firstIndex(where: { $0.id == blockID }),
              let iIndex = notes[nIndex].blocks[bIndex].items.firstIndex(where: { $0.id == itemID })
        else { return }
        notes[nIndex].blocks[bIndex].items[iIndex].isDone.toggle()
        persist()
    }

    func clearQuery() {
        query = ""
    }

    // MARK: - Persistence

    private func load() {
        if let data = try? Data(contentsOf: saveURL),
           let decoded = try? JSONDecoder().decode([Note].self, from: data),
           !decoded.isEmpty {
            notes = decoded
        } else {
            notes = SampleNotes.make()
            persist()
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        try? data.write(to: saveURL, options: .atomic)
    }
}
