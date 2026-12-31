import SwiftUI

private struct SwipeRowHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// Wraps a note card so swiping it left reveals a detached delete button with a gap on the right.
struct SwipeToDeleteRow<Content: View>: View {
    @Binding var isOpen: Bool
    var onDelete: () -> Void
    @ViewBuilder var content: () -> Content

    private let deleteWidth: CGFloat = 72
    private let gap: CGFloat = 10
    private var maxReveal: CGFloat { deleteWidth + gap }

    @State private var dragOffset: CGFloat = 0
    @State private var dragActive = false
    @State private var cardHeight: CGFloat = 0

    var body: some View {
        ZStack(alignment: .trailing) {
            deleteButton
                .opacity(offset < -4 ? 1 : 0)

            content()
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: SwipeRowHeightKey.self, value: proxy.size.height)
                    }
                }
                .offset(x: offset)
                .simultaneousGesture(horizontalSwipe)
                .animation(.spring(response: 0.34, dampingFraction: 0.84), value: isOpen)
        }
        .frame(maxWidth: .infinity)
        .onPreferenceChange(SwipeRowHeightKey.self) { height in
            if abs(height - cardHeight) > 0.5 { cardHeight = height }
        }
        .onChange(of: isOpen) { _, open in
            if !open { dragOffset = 0 }
        }
    }

    private var offset: CGFloat {
        let base: CGFloat = isOpen ? -maxReveal : 0
        return max(-maxReveal, min(0, base + dragOffset))
    }

    private var deleteButton: some View {
        Button {
            dragOffset = 0
            isOpen = false
            onDelete()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .semibold))
                Text("删除")
                    .font(.system(size: 11.5, weight: .medium))
            }
            .foregroundStyle(Color(hex: 0x9E3F33))
            .frame(width: deleteWidth, height: cardHeight > 0 ? cardHeight : 84)
            .glassCard(radius: 16, prominence: 0.74, tintColor: Palette.coral)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("删除笔记")
    }

    private var horizontalSwipe: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                let dx = value.translation.width
                let dy = value.translation.height
                if !dragActive {
                    // Only take over once the gesture is clearly horizontal, so vertical scrolling still works.
                    guard abs(dx) > abs(dy) * 1.2 else { return }
                    dragActive = true
                }
                dragOffset = dx
            }
            .onEnded { value in
                guard dragActive else { return }
                dragActive = false
                let base: CGFloat = isOpen ? -maxReveal : 0
                let projected = base + value.predictedEndTranslation.width
                let shouldOpen = projected < -maxReveal * 0.45
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    isOpen = shouldOpen
                    dragOffset = 0
                }
            }
    }
}
