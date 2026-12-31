import SwiftUI

enum AppTab: Hashable {
    case notes
    case write
    case me
}

struct RootView: View {
    @StateObject private var store = NoteStore()
    @StateObject private var glass = GlassSettings()
    @State private var tab: AppTab = .notes

    var body: some View {
        ZStack {
            GlassBackground()
            content
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(active: tab) { selected in
                if selected == .write {
                    store.startNew()
                }
                if selected == .notes && tab != .notes {
                    store.clearQuery()
                }
                withAnimation(.easeInOut(duration: 0.2)) {
                    tab = selected
                }
            }
        }
        .environment(\.glassOpacity, glass.opacity)
        .background(Palette.background.ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .notes:
            NotesListView(store: store) { note in
                store.open(note)
                withAnimation(.easeInOut(duration: 0.2)) { tab = .write }
            }
            .transition(.opacity)
        case .write:
            EditorView(store: store) {
                store.finishEditing()
                withAnimation(.easeInOut(duration: 0.2)) { tab = .notes }
            }
            .transition(.opacity)
        case .me:
            MeView(store: store, glassOpacity: $glass.opacity)
                .transition(.opacity)
        }
    }
}
