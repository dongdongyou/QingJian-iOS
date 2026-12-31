import SwiftUI

/// Floating Liquid Glass tab bar: same width as the content column, three destinations.
struct BottomBar: View {
    let active: AppTab
    var onSelect: (AppTab) -> Void

    var body: some View {
        HStack(spacing: 2) {
            item(.notes, label: "笔记", icon: "doc.text")
            item(.write, label: "写点什么", icon: "pencil")
            item(.me, label: "我的", icon: "person")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: 520)
        .glassCard(radius: 30, prominence: 0.72)
        .shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity)
    }

    private func item(_ target: AppTab, label: String, icon: String) -> some View {
        let selected = active == target
        return Button {
            onSelect(target)
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: selected ? .semibold : .regular))
                    .frame(height: 22)
                Circle()
                    .fill(selected ? Palette.mint : Color.clear)
                    .frame(width: 3.5, height: 3.5)
            }
            .foregroundStyle(selected ? Palette.mint : Palette.mutedText)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
