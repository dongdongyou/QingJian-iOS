import SwiftUI
import PhotosUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct EditorView: View {
    @ObservedObject var store: NoteStore
    var onFinish: () -> Void

    @FocusState private var titleFocused: Bool
    @FocusState private var bodyFocused: Bool

    @State private var photoItem: PhotosPickerItem?
    @State private var photoLoading = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 4)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    metaRow
                        .padding(.top, 12)

                    if let note = store.editingNote {
                        existingContent(note)
                    } else {
                        draftContent
                    }

                    quickInsert
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button {
                dismissKeyboard()
                onFinish()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.foreground)
                    .frame(width: 36, height: 36)
                    .glassCard(radius: 18, prominence: 0.62)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("返回笔记")

            Spacer()

            Text(store.editingID == nil ? "新笔记 · 草稿" : "已自动保存")
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.mutedText)

            Spacer()

            Button {
                dismissKeyboard()
                onFinish()
            } label: {
                Text("完成")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.mint)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .glassCard(radius: 999, active: true)
            }
            .buttonStyle(.plain)
        }
    }

    private func dismissKeyboard() {
        titleFocused = false
        bodyFocused = false
        #if canImport(UIKit)
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
        #elseif canImport(AppKit)
        NSApp.keyWindow?.makeFirstResponder(nil)
        #endif
    }

    // MARK: - Meta row

    private var metaRow: some View {
        HStack(spacing: 6) {
            ForEach(store.noteCategories, id: \.self) { item in
                categoryChip(item)
            }
            Spacer(minLength: 6)
            Text(metaDateText)
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.mutedText)
                .lineLimit(1)
        }
    }

    private var currentCategory: String {
        store.editingNote?.category ?? store.draftCategory
    }

    private func categoryChip(_ item: String) -> some View {
        let selected = currentCategory == item
        return Button {
            selectCategory(item)
        } label: {
            Text(item)
                .font(.system(size: 12, weight: selected ? .medium : .regular))
                .foregroundStyle(selected ? Palette.mint : Palette.mutedText)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassCard(radius: 999, active: selected, prominence: 0.6)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("分类：\(item)")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .animation(.easeOut(duration: 0.16), value: selected)
    }

    private func selectCategory(_ item: String) {
        if let note = store.editingNote {
            withAnimation(.easeOut(duration: 0.16)) {
                store.updateCategory(noteID: note.id, to: item)
            }
        } else {
            withAnimation(.easeOut(duration: 0.16)) {
                store.draftCategory = item
            }
        }
    }

    private var metaDateText: String {
        if let note = store.editingNote {
            return "\(note.dateText) · \(note.timeText)"
        }
        let now = Date()
        return "\(NoteDate.short(now)) · \(NoteDate.time(now))"
    }

    // MARK: - Existing note

    private func existingContent(_ note: Note) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField("标题", text: titleBinding(for: note), axis: .vertical)
                .font(.system(size: 23, weight: .semibold))
                .foregroundStyle(Palette.foreground)
                .tint(Palette.mint)
                .textFieldStyle(.plain)
                .focused($titleFocused)
                .padding(.top, 14)

            VStack(alignment: .leading, spacing: 13) {
                ForEach(note.blocks) { block in
                    blockView(block, noteID: note.id)
                }
            }
            .padding(.top, 14)
        }
    }

    private func titleBinding(for note: Note) -> Binding<String> {
        Binding(
            get: { store.editingNote?.title ?? note.title },
            set: { store.updateTitle(noteID: note.id, to: $0) }
        )
    }

    // MARK: - Blocks

    @ViewBuilder
    private func blockView(_ block: NoteBlock, noteID: UUID?) -> some View {
        switch block.kind {
        case .paragraph:
            paragraphView(block)
        case .quote, .todos, .tags, .image:
            HStack(alignment: .top, spacing: 8) {
                blockBody(block, noteID: noteID)
                    .frame(maxWidth: .infinity, alignment: .leading)
                BlockRemoveButton {
                    withAnimation(.easeOut(duration: 0.18)) {
                        store.removeBlock(noteID: noteID, blockID: block.id)
                    }
                }
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func paragraphView(_ block: NoteBlock) -> some View {
        Text(
            RichText.markdownHighlighted(
                block.text,
                base: Palette.foreground,
                accent: Palette.mint,
                background: Palette.mintSoft
            )
        )
        .font(.system(size: 15.5))
        .lineSpacing(7)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func blockBody(_ block: NoteBlock, noteID: UUID?) -> some View {
        switch block.kind {
        case .paragraph:
            paragraphView(block)

        case .quote:
            HStack(alignment: .top, spacing: 0) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Palette.mintBorder)
                    .frame(width: 2.5)
                    .frame(maxHeight: .infinity)
                TextField("写一句想记住的话", text: blockTextBinding(block, noteID: noteID), axis: .vertical)
                    .font(.system(size: 14.5))
                    .lineSpacing(5)
                    .foregroundStyle(Palette.mint)
                    .tint(Palette.mint)
                    .textFieldStyle(.plain)
                    .padding(.leading, 11)
            }
            .fixedSize(horizontal: false, vertical: true)

        case .todos:
            VStack(spacing: 0) {
                ForEach(block.items) { item in
                    HStack(alignment: .top, spacing: 9) {
                        Button {
                            store.toggleTodo(noteID: noteID, blockID: block.id, itemID: item.id)
                        } label: {
                            checkbox(isDone: item.isDone)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.isDone ? "取消完成" : "标记完成")

                        TextField("写下一件要做的事", text: todoTextBinding(noteID: noteID, blockID: block.id, item: item), axis: .vertical)
                            .font(.system(size: 14.5))
                            .foregroundStyle(item.isDone ? Palette.mutedText : Palette.foreground)
                            .tint(Palette.mint)
                            .lineSpacing(4)
                            .textFieldStyle(.plain)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 8)
                }

                Button {
                    store.addTodoItem(noteID: noteID, blockID: block.id)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 10, weight: .semibold))
                        Text("添加待办")
                            .font(.system(size: 12.5))
                    }
                    .foregroundStyle(Palette.mint)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 5)
            .glassCard(radius: 15, prominence: 0.55, lightweight: true)

        case .tags:
            TagsBlockView(
                tags: block.tags,
                onAdd: { tag in
                    store.addTag(noteID: noteID, blockID: block.id, tag: tag)
                },
                onRemove: { tag in
                    withAnimation(.easeOut(duration: 0.16)) {
                        store.removeTag(noteID: noteID, blockID: block.id, tag: tag)
                    }
                }
            )

        case .image:
            if let data = block.imageData {
                BlockImageView(data: data)
            }
        }
    }

    private func blockTextBinding(_ block: NoteBlock, noteID: UUID?) -> Binding<String> {
        Binding(
            get: { store.block(noteID: noteID, blockID: block.id)?.text ?? block.text },
            set: { store.updateBlockText(noteID: noteID, blockID: block.id, to: $0) }
        )
    }

    private func todoTextBinding(noteID: UUID?, blockID: UUID, item: TodoItem) -> Binding<String> {
        Binding(
            get: {
                store.block(noteID: noteID, blockID: blockID)?
                    .items.first(where: { $0.id == item.id })?.text ?? item.text
            },
            set: { store.updateTodoItemText(noteID: noteID, blockID: blockID, itemID: item.id, to: $0) }
        )
    }

    private func checkbox(isDone: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                .fill(isDone ? Palette.mintSoft.opacity(0.85) : Color.white.opacity(0.55))
                .overlay {
                    RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                        .strokeBorder(isDone ? Palette.mintBorder : Palette.border, lineWidth: 0.9)
                }
            if isDone {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Palette.mint)
            }
        }
        .frame(width: 17, height: 17)
        .padding(.top, 1)
    }

    // MARK: - New draft

    private var draftContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                if store.draftTitle.isEmpty && !titleFocused {
                    HStack(spacing: 0) {
                        Text("给这一刻起个标题")
                            .font(.system(size: 23, weight: .semibold))
                            .foregroundStyle(Palette.mutedText)
                        BlinkingCaret()
                            .padding(.leading, 3)
                    }
                }
                TextField("", text: $store.draftTitle, axis: .vertical)
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(Palette.foreground)
                    .tint(Palette.mint)
                    .textFieldStyle(.plain)
                    .focused($titleFocused)
            }
            .padding(.top, 14)

            ZStack(alignment: .topLeading) {
                if store.draftBody.isEmpty && !bodyFocused {
                    Text("今天发生了什么？从一句话开始，慢慢写下去。")
                        .font(.system(size: 15.5))
                        .foregroundStyle(Palette.mutedText)
                        .padding(.top, 9)
                        .padding(.leading, 5)
                }
                TextEditor(text: $store.draftBody)
                    .font(.system(size: 15.5))
                    .foregroundStyle(Palette.foreground)
                    .tint(Palette.mint)
                    .lineSpacing(7)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .focused($bodyFocused)
                    .frame(minHeight: 150)
            }
            .padding(.top, 12)

            if !store.draftBlocks.isEmpty {
                VStack(alignment: .leading, spacing: 13) {
                    ForEach(store.draftBlocks) { block in
                        blockView(block, noteID: nil)
                    }
                }
                .padding(.top, 14)
            }
        }
        .animation(.easeOut(duration: 0.14), value: titleFocused)
        .animation(.easeOut(duration: 0.14), value: bodyFocused)
    }

    // MARK: - Quick insert

    private var quickInsert: some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle()
                .fill(Palette.border.opacity(0.45))
                .frame(height: 0.5)
            Text("快速插入")
                .font(.system(size: 12))
                .foregroundStyle(Palette.mutedText)
            HStack(spacing: 8) {
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { store.insertTodo() }
                } label: {
                    InsertChip(icon: "checklist", title: "待办")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("插入待办")

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { store.insertQuote() }
                } label: {
                    InsertChip(icon: "text.quote", title: "引用")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("插入引用")

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { store.insertTags() }
                } label: {
                    InsertChip(icon: "tag", title: "标签")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("插入标签")

                PhotosPicker(selection: $photoItem, matching: .images) {
                    InsertChip(icon: "photo", title: photoLoading ? "载入中" : "图片")
                }
                .buttonStyle(.plain)
                .disabled(photoLoading)
                .accessibilityLabel("插入图片")
                .onChange(of: photoItem) { _, newItem in
                    loadPickedImage(newItem)
                }
            }
        }
        .padding(.top, 22)
    }

    private func loadPickedImage(_ item: PhotosPickerItem?) {
        guard let item else { return }
        photoLoading = true
        Task {
            let raw = try? await item.loadTransferable(type: Data.self)
            let compressed: Data? = await Task.detached(priority: .userInitiated) {
                guard let raw else { return nil }
                return ImageCodec.compressedJPEG(from: raw)
            }.value
            await MainActor.run {
                photoLoading = false
                if let compressed {
                    withAnimation(.easeOut(duration: 0.2)) {
                        store.insertImage(compressed)
                    }
                }
                photoItem = nil
            }
        }
    }
}
