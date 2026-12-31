import SwiftUI

/// Floating glass toast shown for 5 seconds after deleting a note, with an undo action and countdown bar.
struct UndoToast: View {
    let title: String
    var onUndo: () -> Void

    @State private var progress: CGFloat = 1

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Palette.coral)
                Text("已删除「\(title)」")
                    .font(.system(size: 13.5))
                    .foregroundStyle(Palette.foreground)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Button("撤销") {
                    onUndo()
                }
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(Palette.mint)
                .buttonStyle(.plain)
                .accessibilityLabel("撤销删除")
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 10)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Palette.mint.opacity(0.12))
                    Capsule()
                        .fill(Palette.mint.opacity(0.6))
                        .frame(width: max(2, geo.size.width * progress))
                }
                .frame(height: 2.5)
            }
            .frame(height: 2.5)
            .padding(.horizontal, 18)
            .padding(.bottom, 9)
        }
        .frame(maxWidth: 380)
        .glassCard(radius: 22, prominence: 0.95, interactive: false)
        .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 8)
        .onAppear {
            withAnimation(.linear(duration: 5)) { progress = 0 }
        }
    }
}
