import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Palette

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}

enum Palette {
    static let background = Color(hex: 0xF7FBFA)
    static let foreground = Color(hex: 0x1F2E2B)
    static let mutedText = Color(hex: 0x7A918C)
    static let border = Color(hex: 0xD3E4DE)
    static let mint = Color(hex: 0x2F8F7F)
    static let mintSoft = Color(hex: 0xCFEEE4)
    static let mintBorder = Color(hex: 0x8BCFBF)
    static let mintSub = Color(hex: 0x5AA596)
    static let coral = Color(hex: 0xF0B4A6)
}

// MARK: - Glass opacity

private struct GlassOpacityKey: EnvironmentKey {
    static let defaultValue: Double = 0.62
}

extension EnvironmentValues {
    /// 0.15 (very clear) … 1.0 (frostier); drives every `.glassCard` surface.
    var glassOpacity: Double {
        get { self[GlassOpacityKey.self] }
        set { self[GlassOpacityKey.self] = newValue }
    }
}

// MARK: - Liquid Glass surface

/// macOS 26+ / iOS 26+ renders the real Liquid Glass material (`.glassEffect`);
/// older systems fall back to the frosted-material card used in earlier iterations.
struct GlassCardModifier: ViewModifier {
    var radius: CGFloat = 16
    var active: Bool = false
    var prominence: Double = 0.58
    var interactive: Bool = true
    var tintColor: Color? = nil
    /// 滚动列表里的卡片（数量多、随滚动逐帧移动）用更轻的磨砂材质绘制，
    /// 避免每个卡片每帧重新合成 Liquid Glass 造成滚动掉帧。
    var lightweight: Bool = false

    @Environment(\.glassOpacity) private var glassOpacity

    /// Lightweight cards are only needed on iOS, where scrolling content is GPU-sensitive;
    /// macOS keeps the real Liquid Glass material for list cards.
    private var usesLightweightMaterial: Bool {
        #if os(iOS)
        return lightweight
        #else
        return false
        #endif
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if usesLightweightMaterial {
            frostedGlass(content)
        } else if #available(iOS 26.0, macOS 26.0, *) {
            content.glassEffect(liquidGlass, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            legacyGlass(content)
        }
    }

    /// Cheap scrolling-card material: one system blur + tint + hairline border, no drop shadow.
    @ViewBuilder
    private func frostedGlass(_ content: Content) -> some View {
        let scale = 0.35 + 1.05 * glassOpacity
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(frostedFill(scale: scale))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(frostedBorder, lineWidth: 0.6)
            }
    }

    private func frostedFill(scale: Double) -> Color {
        if let tintColor { return tintColor.opacity(0.42) }
        return active
            ? Palette.mintSoft.opacity(min(1, 0.72 * scale))
            : Color.white.opacity(min(1, prominence * scale))
    }

    private var frostedBorder: Color {
        if let tintColor { return tintColor.opacity(0.75) }
        return active ? Palette.mintBorder.opacity(0.75) : Palette.border.opacity(0.55)
    }

    @available(iOS 26.0, macOS 26.0, *)
    private var liquidGlass: Glass {
        // Below ~38% the material switches to the clearer system glass; above it stays regular glass.
        let base: Glass = glassOpacity <= 0.38 ? .clear : .regular
        if let tintColor {
            let tinted = base.tint(tintColor.opacity(0.45))
            return interactive ? tinted.interactive() : tinted
        }
        if active {
            let alpha = 0.18 + 0.22 * glassOpacity
            return interactive ? base.tint(Palette.mint.opacity(alpha)).interactive() : base.tint(Palette.mint.opacity(alpha))
        }
        // Denser panels (suggestion list, floating tab bar) get a little more white tint for legibility;
        // list cards stay almost untinted so the wallpaper colours refract through.
        let boost = max(0, min(1, (prominence - 0.55) / 0.4))
        let spread = (glassOpacity - 0.62) / 0.38   // -1.24 at 0.15 … +1.0 at 1.0
        var white = 0.05 + 0.24 * boost + spread * 0.42
        if prominence > 0.85 { white = max(0.10, white) }
        white = min(max(white, 0), 0.9)
        return interactive ? base.tint(Color.white.opacity(white)).interactive() : base.tint(Color.white.opacity(white))
    }

    private func legacyFill(scale: Double) -> Color {
        if let tintColor { return tintColor.opacity(0.42) }
        return active
            ? Palette.mintSoft.opacity(min(1, 0.72 * scale))
            : Color.white.opacity(min(1, prominence * scale))
    }

    @ViewBuilder
    private func legacyGlass(_ content: Content) -> some View {
        let scale = 0.35 + 1.05 * glassOpacity // 1.0 at the default 0.62
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(legacyFill(scale: scale))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        tintColor?.opacity(0.75) ?? (active ? Palette.mintBorder.opacity(0.75) : Palette.border.opacity(0.55)),
                        lineWidth: 0.6
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.8), Color.white.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(
                color: active ? Palette.mint.opacity(0.22) : Color.black.opacity(0.07),
                radius: active ? 12 : 9,
                x: 0,
                y: active ? 7 : 5
            )
    }
}

extension View {
    func glassCard(radius: CGFloat = 16, active: Bool = false, prominence: Double = 0.58, interactive: Bool = true, tintColor: Color? = nil, lightweight: Bool = false) -> some View {
        modifier(GlassCardModifier(radius: radius, active: active, prominence: prominence, interactive: interactive, tintColor: tintColor, lightweight: lightweight))
    }
}

// MARK: - Ambient background

struct GlassBackground: View {
    var body: some View {
        ZStack {
            Palette.background
            GeometryReader { geo in
                ZStack {
                    // 光斑本身就是径向渐变（边缘自然淡出），不再叠加大半径模糊，
                    // 省掉一层全屏离屏渲染，iOS 滚动时 GPU 压力小很多。
                    // 色相整体提亮为低饱和粉彩，再叠一层白色柔光，让玻璃面板显得更透亮。
                    blob(Color(hex: 0x9FE9DB), alpha: 0.68, size: 680, x: geo.size.width * 0.14, y: geo.size.height * 0.08)
                    blob(Color(hex: 0xB5D6FF), alpha: 0.60, size: 680, x: geo.size.width * 0.88, y: geo.size.height * 0.20)
                    blob(Color(hex: 0xDDD0FF), alpha: 0.54, size: 660, x: geo.size.width * 0.08, y: geo.size.height * 0.60)
                    blob(Color(hex: 0xA9EFE6), alpha: 0.62, size: 700, x: geo.size.width * 0.90, y: geo.size.height * 0.86)
                    blob(Color(hex: 0xFFE4C9), alpha: 0.52, size: 620, x: geo.size.width * 0.46, y: geo.size.height * 0.95)
                    blob(Color.white, alpha: 0.80, size: 760, x: geo.size.width * 0.50, y: geo.size.height * 0.36)
                }
                .drawingGroup()
            }
        }
        .ignoresSafeArea()
    }

    private func blob(_ color: Color, alpha: Double, size: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(alpha), color.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: size * 0.5
                )
            )
            .frame(width: size, height: size)
            .position(x: x, y: y)
    }
}

// MARK: - Motion helper

enum AppMotion {
    static var reduceMotion: Bool {
        #if canImport(UIKit)
        return UIAccessibility.isReduceMotionEnabled
        #elseif canImport(AppKit)
        return NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        #else
        return false
        #endif
    }
}

extension View {
    /// iOS 上随滚动收起键盘；macOS 上没有软键盘，直接原样返回。
    @ViewBuilder
    func dismissKeyboardOnScroll() -> some View {
        #if os(iOS)
        self.scrollDismissesKeyboard(.interactively)
        #else
        self
        #endif
    }

    /// iOS 上关闭首字母自动大写；macOS 没有这个开关。
    @ViewBuilder
    func noAutocapitalization() -> some View {
        #if os(iOS)
        self.textInputAutocapitalization(.never)
        #else
        self
        #endif
    }
}
