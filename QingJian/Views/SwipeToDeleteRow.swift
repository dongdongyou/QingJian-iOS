import SwiftUI
#if os(macOS)
import AppKit
#endif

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
            if offset < -4 {
                deleteButton
                    .transition(.opacity)
            }

            content()
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    if abs(height - cardHeight) > 0.5 { cardHeight = height }
                }
                .background {
                    #if os(macOS)
                    TrackpadSwipeObserver { direction in
                        handleTrackpadSwipe(direction)
                    }
                    #endif
                }
                .offset(x: offset)
                .simultaneousGesture(horizontalSwipe)
                .animation(.spring(response: 0.34, dampingFraction: 0.84), value: isOpen)
        }
        .frame(maxWidth: .infinity)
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
            .glassCard(radius: 16, prominence: 0.74, tintColor: Palette.coral, lightweight: true)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("删除笔记")
    }

    #if os(macOS)
    /// macOS 触控板双指横滑不会触发 DragGesture，这里用本地事件监听补齐：
    /// 只有向左滑才展开删除按钮，向右滑则收起。
    private func handleTrackpadSwipe(_ direction: TrackpadSwipeDirection) {
        switch direction {
        case .left:
            guard !isOpen else { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                dragOffset = 0
                isOpen = true
            }
        case .right:
            guard isOpen else { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                dragOffset = 0
                isOpen = false
            }
        }
    }
    #endif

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

#if os(macOS)
/// Invisible NSView that watches trackpad two-finger horizontal scrolls over the row without consuming them.
/// Scroll delta sign convention: negative scrollingDeltaX means the content is being pushed left.
enum TrackpadSwipeDirection {
    case left
    case right
}

private struct TrackpadSwipeObserver: NSViewRepresentable {
    var onSwipe: (TrackpadSwipeDirection) -> Void

    func makeNSView(context: Context) -> SwipeObserverView {
        let view = SwipeObserverView()
        view.onSwipe = onSwipe
        return view
    }

    func updateNSView(_ nsView: SwipeObserverView, context: Context) {
        nsView.onSwipe = onSwipe
    }

    static func dismantleNSView(_ nsView: SwipeObserverView, coordinator: ()) {
        nsView.stopMonitoring()
    }
}

final class SwipeObserverView: NSView {
    var onSwipe: ((TrackpadSwipeDirection) -> Void)?

    private var monitor: Any?
    private var accumulated: CGFloat = 0
    private var triggered = false
    private var resetWork: DispatchWorkItem?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            startMonitoring()
        } else {
            stopMonitoring()
        }
    }

    deinit {
        stopMonitoring()
    }

    private func startMonitoring() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel]) { [weak self] event in
            guard let self, let window = self.window, event.window === window else { return event }
            let point = self.convert(event.locationInWindow, from: nil)
            guard self.bounds.width > 0, self.bounds.height > 0, self.bounds.contains(point) else { return event }
            self.handle(event)
            return event // never consume: vertical scrolling keeps working
        }
    }

    func stopMonitoring() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
        resetWork?.cancel()
        resetWork = nil
    }

    private func handle(_ event: NSEvent) {
        let dx = event.scrollingDeltaX
        let dy = event.scrollingDeltaY
        guard abs(dx) > 0.5, abs(dx) > abs(dy) * 1.25 else { return }

        let phase = event.phase
        let momentum = event.momentumPhase

        if phase.contains(.began) {
            accumulated = 0
            triggered = false
        }
        accumulated += dx

        if !triggered, abs(accumulated) > 20 {
            triggered = true
            let direction: TrackpadSwipeDirection = accumulated < 0 ? .left : .right
            DispatchQueue.main.async { [weak self] in
                self?.onSwipe?(direction)
            }
        }

        if momentum.contains(.ended) {
            accumulated = 0
            triggered = false
        } else if phase.isEmpty && momentum.isEmpty {
            // Classic mouse wheels arrive without phases; reset after a short idle.
            resetWork?.cancel()
            let work = DispatchWorkItem { [weak self] in
                self?.accumulated = 0
                self?.triggered = false
            }
            resetWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
        }
    }
}
#endif
