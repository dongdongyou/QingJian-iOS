import SwiftUI

struct MeView: View {
    @ObservedObject var store: NoteStore
    @Binding var glassOpacity: Double

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(NoteDate.todayLine())
                    .font(.system(size: 12.5))
                    .foregroundStyle(Palette.mutedText)
                    .padding(.top, 10)

                Text("我的")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(Palette.foreground)
                    .padding(.top, 3)

                profileCard
                    .padding(.top, 14)

                HStack(spacing: 9) {
                    statCard("\(store.notes.count)", "笔记")
                    statCard("\(store.tagsCount)", "标签")
                    statCard("\(store.streakDays)", "连续天数")
                }
                .padding(.top, 10)

                Text("偏好设置")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.mutedText)
                    .padding(.top, 18)
                    .padding(.leading, 2)

                settingsCard
                    .padding(.top, 8)

                Text("青笺 1.2.0")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.mutedText)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 22)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Cards

    private var profileCard: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("小林")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.foreground)
                Text("记录第 \(store.streakDays) 天 · 已写下 \(store.notes.count) 篇笔记")
                    .font(.system(size: 12.5))
                    .foregroundStyle(Palette.mutedText)
            }
            Spacer(minLength: 6)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Palette.mutedText)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 15)
        .glassCard(radius: 18, prominence: 0.58)
    }

    private func statCard(_ value: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Palette.foreground)
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(Palette.mutedText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .glassCard(radius: 16, prominence: 0.58)
    }

    private var settingsCard: some View {
        VStack(spacing: 0) {
            settingRow("毛玻璃外观", first: true) { EnabledChip() }
            opacityRow
            settingRow("每日提醒") { valueText("21:00") }
            settingRow("标签管理") { valueText("\(store.tagsCount) 个") }
            settingRow("导出与备份", showsChevron: true) { valueText("iCloud") }
        }
        .glassCard(radius: 16, prominence: 0.58)
    }

    /// 玻璃透明度滑杆：对所有 Liquid Glass 面板实时生效。
    private var opacityRow: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Text("玻璃透明度")
                    .font(.system(size: 14.5))
                    .foregroundStyle(Palette.foreground)
                Spacer(minLength: 8)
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
        .padding(.vertical, 12)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.border.opacity(0.45))
                .frame(height: 0.5)
                .padding(.horizontal, 15)
        }
    }

    private func valueText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12.5))
            .foregroundStyle(Palette.mutedText)
    }

    private func settingRow<Accessory: View>(
        _ label: String,
        first: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder accessory: () -> Accessory
    ) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 14.5))
                .foregroundStyle(Palette.foreground)
            Spacer(minLength: 8)
            accessory()
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Palette.mutedText)
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 13)
        .overlay(alignment: .top) {
            if !first {
                Rectangle()
                    .fill(Palette.border.opacity(0.45))
                    .frame(height: 0.5)
                    .padding(.horizontal, 15)
            }
        }
    }
}
