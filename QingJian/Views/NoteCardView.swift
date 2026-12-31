import SwiftUI

struct NoteCardView: View {
    let note: Note
    let isActive: Bool
    let query: String
    var onTap: () -> Void

    private var titleColor: Color { isActive ? Palette.mint : Palette.foreground }
    private var subColor: Color { isActive ? Palette.mintSub : Palette.mutedText }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 5) {
                    if note.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(titleColor)
                            .rotationEffect(.degrees(35))
                    }
                    Text(
                        RichText.searchHighlighted(
                            note.title,
                            query: query,
                            base: titleColor,
                            accent: Palette.mint,
                            background: Palette.mintSoft
                        )
                    )
                    .font(.system(size: 16, weight: .medium))
                    .lineLimit(1, reservesSpace: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Text(
                    RichText.searchHighlighted(
                        note.excerpt,
                        query: query,
                        base: subColor,
                        accent: Palette.mint,
                        background: Palette.mintSoft
                    )
                )
                .font(.system(size: 13.5))
                .lineSpacing(3)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)

                HStack {
                    Text(note.dateText)
                        .font(.system(size: 12))
                        .foregroundStyle(subColor)
                    Spacer()
                    Text(note.category)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Palette.mint)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Palette.mintSoft.opacity(isActive ? 0.55 : 0.85)))
                        .overlay(Capsule().strokeBorder(Palette.mintBorder.opacity(0.85), lineWidth: 0.6))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .glassCard(radius: 16, active: isActive, prominence: 0.58, interactive: false, lightweight: true)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
