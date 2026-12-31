import SwiftUI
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
                .font(.system(size: 12, weight: selected ? .semibold : .regular))
                .foregroundStyle(selected ? Palette.mint : Palette.foreground.opacity(0.62))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(selected ? Palette.mintSoft.opacity(0.9) : Color.white.opacity(0.42))
                )
                .overlay(
                    Capsule().strokeBorder(
                        selected ? Palette.mintBorder.opacity(0.85) : Palette.border.opacity(0.8),
                        lineWidth: 0.6
                    )
                )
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

    @ViewBuilder
    private func blockView(_ block: NoteBlock, noteID: UUID) -> some View {
        switch block.kind {
        case .paragraph:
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

        case .quote:
            HStack(alignment: .top, spacing: 0) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Palette.mintBorder)
                    .frame(width: 2.5)
                    .frame(maxHeight: .infinity)
                Text(
                    RichText.markdownHighlighted(
                        block.text,
                        base: Palette.mint,
                        accent: Palette.mint,
                        background: Palette.mintSoft
                    )
                )
                .font(.system(size: 14.5))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 11)
            }
            .fixedSize(horizontal: false, vertical: true)

        case .todos:
            VStack(spacing: 0) {
                ForEach(block.items) { item in
                    Button {
                        store.toggleTodo(noteID: noteID, blockID: block.id, itemID: item.id)
                    } label: {
                        HStack(alignment: .top, spacing: 9) {
                            checkbox(isDone: item.isDone)
                            Text(item.text)
                                .font(.system(size: 14.5))
                                .foregroundStyle(item.isDone ? Palette.mutedText : Palette.foreground)
                                .strikethrough(item.isDone, color: Palette.mutedText)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 5)
            .glassCard(radius: 15, prominence: 0.55)
        }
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
                if store.draftTitle.isEmpty {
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
                if store.draftBody.isEmpty {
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
                    .frame(minHeight: 190)
            }
            .padding(.top, 12)
        }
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
                InsertChip(icon: "checklist", title: "待办")
                InsertChip(icon: "text.quote", title: "引用")
                InsertChip(icon: "tag", title: "标签")
                InsertChip(icon: "photo", title: "图片")
            }
        }
        .padding(.top, 22)
    }
}
