import SwiftUI

/// Floating Liquid Glass tab bar: same width as the content column, with an opacity control.
struct BottomBar: View {
    let active: AppTab
    @Binding var glassOpacity: Double
    var onSelect: (AppTab) -> Void

    @State private var showOpacityPanel = false

    var body: some View {
        HStack(spacing: 2) {
            item(.notes, label: "笔记", icon: "doc.text")
            item(.write, label: "写点什么", icon: "pencil")
            item(.me, label: "我的", icon: "person")

            Rectangle()
                .fill(Palette.border.opacity(0.55))
                .frame(width: 1, height: 26)
                .padding(.horizontal, 4)

            opacityButton
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: 520)
        .glassCard(radius: 30, prominence: 0.72)
        .shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
        .overlay(alignment: .top) {
            if showOpacityPanel {
                opacityPanel
                    .offset(y: -104)
                    .transition(.scale(scale: 0.92, anchor: .bottom).combined(with: .opacity))
            }
        }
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

    private var opacityButton: some View {
        Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                showOpacityPanel.toggle()
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "circle.lefthalf.filled")
                    .font(.system(size: 18, weight: showOpacityPanel ? .semibold : .regular))
                    .frame(height: 22)
                Circle()
                    .fill(showOpacityPanel ? Palette.mint : Color.clear)
                    .frame(width: 3.5, height: 3.5)
            }
            .foregroundStyle(showOpacityPanel ? Palette.mint : Palette.mutedText)
            .frame(width: 54, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("调节玻璃透明度")
        .accessibilityValue("\(Int(glassOpacity * 100))%")
    }

    private var opacityPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("玻璃透明度")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.foreground)
                Spacer()
                Text("\(Int(glassOpacity * 100))%")
                    .font(.system(size: 12.5, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(Palette.mint)
            }

            HStack(spacing: 9) {
                Image(systemName: "drop")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.mutedText)
                Slider(value: $glassOpacity, in: 0.15...1.0)
                    .tint(Palette.mint)
                    .controlSize(.small)
                Image(systemName: "drop.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.mutedText)
            }

            Text("向左更通透，向右更厚实")
                .font(.system(size: 11))
                .foregroundStyle(Palette.mutedText)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 13)
        .frame(width: 300)
        .glassCard(radius: 22, prominence: 0.95)
        .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 8)
    }
}
