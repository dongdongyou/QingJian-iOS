import SwiftUI

private struct ContentWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct NotesListView: View {
    @ObservedObject var store: NoteStore
    var onOpen: (Note) -> Void

    @FocusState private var searchFocused: Bool
    @State private var showSuggestions = false
    @State private var isSearching = false
    @State private var contentWidth: CGFloat = 0
    @State private var swipedNoteID: UUID?

    private var fieldWidth: CGFloat {
        contentWidth > 0 ? contentWidth * 0.5 : 280
    }

    private var trimmedQuery: String {
        store.query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 20)
                .padding(.top, 10)

            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    Group {
                        if isSearching {
                            searchBarRow
                        } else {
                            chipsRow
                        }
                    }
                    .padding(.top, 12)

                    listArea
                }

                if showSuggestions && !trimmedQuery.isEmpty && isSearching {
                    suggestionPanel
                        .frame(width: fieldWidth)
                        .padding(.top, 58)
                        .zIndex(10)
                        .transition(
                            .asymmetric(
                                insertion: .scale(scale: 0.96, anchor: .top).combined(with: .opacity),
                                removal: .opacity
                            )
                        )
                }
            }
            .simultaneousGesture(
                TapGesture().onEnded { hideSuggestions() }
            )
        }
        .animation(.easeInOut(duration: 0.2), value: isSearching)
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: ContentWidthKey.self, value: proxy.size.width)
            }
        }
        .onPreferenceChange(ContentWidthKey.self) { width in
            if abs(width - contentWidth) > 0.5 { contentWidth = width }
        }
        // Debounced: waits for typing to pause before popping the suggestion panel.
        .task(id: store.query) {
            await popSuggestionsIfNeeded(after: 0.24)
        }
        .task(id: searchFocused) {
            guard searchFocused else {
                withAnimation(.easeOut(duration: 0.15)) { showSuggestions = false }
                return
            }
            guard !trimmedQuery.isEmpty else { return }
            try? await Task.sleep(nanoseconds: 160_000_000)
            guard !Task.isCancelled, searchFocused else { return }
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                showSuggestions = true
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(NoteDate.todayLine())
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.mutedText)
            Text(NoteDate.greeting())
                .font(.system(size: 23, weight: .semibold))
                .foregroundStyle(Palette.foreground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Search

    /// Expanded search field shown after tapping the magnifier chip next to 生活.
    /// Half the width of the content column, centered, with a neutral glass capsule (no tinted focus frame).
    private var searchBarRow: some View {
        ZStack {
            searchField
                .frame(width: fieldWidth)

            HStack {
                Spacer()
                Button("取消") {
                    cancelSearch()
                }
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(Palette.mint)
                .buttonStyle(.plain)
                .accessibilityLabel("取消搜索")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
    }

    private var searchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Palette.mutedText)

            TextField("搜索笔记、标签或日期", text: $store.query)
                .font(.system(size: 14.5))
                .foregroundStyle(Palette.foreground)
                .tint(Palette.mint)
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .noAutocapitalization()
                .onSubmit {
                    if !trimmedQuery.isEmpty, let first = store.filteredNotes().first {
                        open(first)
                    }
                }

            if !store.query.isEmpty {
                Button {
                    clearSearch(keepFocus: true)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Palette.mutedText)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Palette.foreground.opacity(0.08)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清空搜索")
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassCard(radius: 999, prominence: 0.68, interactive: false)
        .animation(.easeOut(duration: 0.16), value: store.query.isEmpty)
    }

    // MARK: - Suggestions

    private var suggestionPanel: some View {
        let matches = store.filteredNotes()
        let items = Array(matches.prefix(4))

        return VStack(spacing: 0) {
            HStack {
                Text("搜索建议")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.mutedText)
                Spacer()
                Text(matches.isEmpty ? "暂无匹配" : "\(matches.count) 条匹配")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.mutedText)
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .padding(.bottom, 6)

            if items.isEmpty {
                Text("没找到相关笔记，换个关键词试试")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.mutedText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            } else {
                VStack(spacing: 2) {
                    ForEach(items) { note in
                        Button {
                            open(note)
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Palette.mint)
                                Text(
                                    RichText.searchHighlighted(
                                        note.title,
                                        query: trimmedQuery,
                                        base: Palette.foreground,
                                        accent: Palette.mint,
                                        background: Palette.mintSoft
                                    )
                                )
                                .font(.system(size: 13.5, weight: .medium))
                                .lineLimit(1)
                                Spacer(minLength: 6)
                                Text("\(note.category) · \(note.dateText)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Palette.mutedText)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .background(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(Palette.mintSoft.opacity(0.45))
                        )
                    }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
            }

            HStack(spacing: 5) {
                Text("轻点打开对应笔记")
                Spacer()
                Text("停顿后自动出现")
            }
            .font(.system(size: 11))
            .foregroundStyle(Palette.mutedText)
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 10)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Palette.border.opacity(0.45))
                    .frame(height: 0.5)
                    .padding(.top, 2)
                    .padding(.horizontal, 6)
            }
        }
        .padding(.bottom, 2)
        .glassCard(radius: 22, prominence: 0.92)
    }

    // MARK: - Category chips

    private var chipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(store.categories, id: \.self) { item in
                    let selected = item == store.category
                    Button {
                        store.category = item
                        swipedNoteID = nil
                        hideSuggestions()
                    } label: {
                        Text(item)
                            .font(.system(size: 13.5, weight: selected ? .medium : .regular))
                            .foregroundStyle(selected ? Palette.mint : Palette.mutedText)
                            .frame(width: 55, height: 34)
                            .glassCard(radius: 999, active: selected, prominence: 0.6)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    beginSearch()
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Palette.mutedText)
                        .frame(width: 55, height: 34)
                        .glassCard(radius: 999, prominence: 0.6)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("搜索笔记")
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - List

    private var listArea: some View {
        let results = store.filteredNotes()
        return ScrollView {
            LazyVStack(spacing: 9) {
                if !trimmedQuery.isEmpty && !showSuggestions {
                    resultSummary(count: results.count)
                }

                if results.isEmpty {
                    if trimmedQuery.isEmpty {
                        Text("这个分类下还没有笔记")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.mutedText)
                            .padding(.top, 44)
                    } else {
                        emptyResult
                    }
                } else {
                    ForEach(results) { note in
                        SwipeToDeleteRow(isOpen: rowOpenBinding(for: note)) {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                store.delete(noteID: note.id)
                            }
                            if swipedNoteID == note.id { swipedNoteID = nil }
                        } content: {
                            NoteCardView(
                                note: note,
                                isActive: store.editingID == note.id,
                                query: trimmedQuery
                            ) {
                                if swipedNoteID == note.id {
                                    withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                                        swipedNoteID = nil
                                    }
                                } else {
                                    open(note)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
        }
        .dismissKeyboardOnScroll()
        .simultaneousGesture(
            DragGesture(minimumDistance: 10).onChanged { _ in hideSuggestions() }
        )
    }

    private func resultSummary(count: Int) -> some View {
        HStack(spacing: 8) {
            Text(
                count > 0
                    ? "找到 \(count) 篇与「\(trimmedQuery)」相关的笔记"
                    : "没有与「\(trimmedQuery)」相关的内容"
            )
            .font(.system(size: 11.5))
            .foregroundStyle(Palette.mutedText)
            .lineLimit(2)
            Spacer(minLength: 4)
            if count > 0 {
                Button("清空") {
                    clearSearch(keepFocus: true)
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.mint)
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 2)
        .padding(.bottom, 2)
    }

    private var emptyResult: some View {
        VStack(spacing: 6) {
            Text("没有找到相关笔记")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Palette.foreground)
            Text("换个关键词，或清空搜索看看全部")
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.mutedText)
            Button {
                clearSearch(keepFocus: false)
            } label: {
                Text("清空搜索")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Palette.mint)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .glassCard(radius: 999, active: true)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }

    // MARK: - Actions

    private func rowOpenBinding(for note: Note) -> Binding<Bool> {
        Binding(
            get: { swipedNoteID == note.id },
            set: { newValue in
                if newValue {
                    swipedNoteID = note.id
                } else if swipedNoteID == note.id {
                    swipedNoteID = nil
                }
            }
        )
    }

    private func open(_ note: Note) {
        swipedNoteID = nil
        withAnimation(.easeOut(duration: 0.15)) {
            showSuggestions = false
        }
        searchFocused = false
        store.clearQuery()
        onOpen(note)
    }

    private func beginSearch() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.86)) {
            isSearching = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            searchFocused = true
        }
    }

    private func cancelSearch() {
        withAnimation(.easeOut(duration: 0.15)) {
            showSuggestions = false
        }
        searchFocused = false
        store.clearQuery()
        withAnimation(.easeInOut(duration: 0.2)) {
            isSearching = false
        }
    }

    private func clearSearch(keepFocus: Bool) {
        withAnimation(.easeOut(duration: 0.15)) {
            showSuggestions = false
        }
        store.clearQuery()
        if keepFocus {
            DispatchQueue.main.async {
                searchFocused = true
            }
        }
    }

    private func popSuggestionsIfNeeded(after delay: Double) async {
        let keyword = store.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else {
            withAnimation(.easeOut(duration: 0.15)) { showSuggestions = false }
            return
        }
        withAnimation(.easeOut(duration: 0.12)) { showSuggestions = false }
        try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        guard !Task.isCancelled else { return }
        let latest = store.query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !latest.isEmpty else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            showSuggestions = true
        }
    }

    private func hideSuggestions() {
        if showSuggestions {
            withAnimation(.easeOut(duration: 0.15)) {
                showSuggestions = false
            }
        }
    }
}
