import SwiftUI

struct BottomBar: View {
    let active: AppTab
    var onSelect: (AppTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            item(.notes, label: "笔记", icon: "doc.text")
            item(.write, label: "写点什么", icon: "pencil")
            item(.me, label: "我的", icon: "person")
        }
        .padding(.top, 8)
        .padding(.bottom, 2)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Color.white.opacity(0.55))
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Palette.border.opacity(0.55))
                        .frame(height: 0.5)
                }
                .ignoresSafeArea(edges: .bottom)
                .shadow(color: Color.black.opacity(0.05), radius: 10, y: -6)
        }
    }

    private func item(_ target: AppTab, label: String, icon: String) -> some View {
        let selected = active == target
        return Button {
            onSelect(target)
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: selected ? .medium : .regular))
                    .frame(height: 22)
                Circle()
                    .fill(selected ? Palette.mint : Color.clear)
                    .frame(width: 3.5, height: 3.5)
            }
            .foregroundStyle(selected ? Palette.mint : Palette.mutedText)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
