import SwiftUI

/// Mint category pill with thin glass border.
struct MintTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(Palette.mint)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Capsule().fill(Palette.mintSoft.opacity(0.85)))
            .overlay(
                Capsule().strokeBorder(Palette.mintBorder.opacity(0.85), lineWidth: 0.6)
            )
    }
}

/// Blinking text cursor shown on the empty draft title.
struct BlinkingCaret: View {
    @State private var visible = true

    var body: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(Palette.mint)
            .frame(width: 2, height: 24)
            .opacity(visible ? 1 : 0)
            .onAppear {
                guard !AppMotion.reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                    visible = false
                }
            }
    }
}

/// Quick-insert pill at the bottom of the editor.
struct InsertChip: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .medium))
            Text(title)
                .font(.system(size: 12.5))
        }
        .foregroundStyle(Palette.mutedText)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .glassCard(radius: 999, prominence: 0.55)
    }
}

/// Small cap for the `已开启` chip in the settings card.
struct EnabledChip: View {
    var body: some View {
        Text("已开启")
            .font(.system(size: 11.5, weight: .medium))
            .foregroundStyle(Palette.mint)
            .padding(.horizontal, 9)
            .padding(.vertical, 2)
            .background(Capsule().fill(Palette.mintSoft.opacity(0.9)))
            .overlay(Capsule().strokeBorder(Palette.mintBorder.opacity(0.85), lineWidth: 0.6))
    }
}
