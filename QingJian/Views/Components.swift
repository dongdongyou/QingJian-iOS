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

// MARK: - Image blocks

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Decodes, downscales and re-encodes picked photos before they are stored inside a note.
enum ImageCodec {
    static let maxDimension: CGFloat = 1440
    static let jpegQuality: CGFloat = 0.8

    static func compressedJPEG(from data: Data, maxDimension: CGFloat = ImageCodec.maxDimension, quality: CGFloat = ImageCodec.jpegQuality) -> Data? {
        #if canImport(UIKit)
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        let maxSide = max(size.width, size.height)
        let target: CGSize
        if maxSide > maxDimension {
            let scale = maxDimension / maxSide
            target = CGSize(width: max(1, (size.width * scale).rounded()), height: max(1, (size.height * scale).rounded()))
        } else {
            target = size
        }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: quality)
        #elseif canImport(AppKit)
        guard let image = NSImage(data: data) else { return nil }
        var rect = CGRect(origin: .zero, size: image.size)
        guard let cg = image.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return nil }
        let w = cg.width, h = cg.height
        let maxSide = max(w, h)
        let scale = CGFloat(maxSide) > maxDimension ? maxDimension / CGFloat(maxSide) : 1
        let nw = max(1, Int((CGFloat(w) * scale).rounded()))
        let nh = max(1, Int((CGFloat(h) * scale).rounded()))
        guard let ctx = CGContext(
            data: nil,
            width: nw,
            height: nh,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else { return nil }
        ctx.interpolationQuality = .high
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: nw, height: nh))
        guard let out = ctx.makeImage() else { return nil }
        let rep = NSBitmapImageRep(cgImage: out)
        return rep.representation(using: .jpeg, properties: [.compressionFactor: quality])
        #else
        return nil
        #endif
    }
}

/// Renders a stored image block with a fixed-height rounded frame.
struct BlockImageView: View {
    let data: Data
    var height: CGFloat = 190

    var body: some View {
        GeometryReader { geo in
            platformImage
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: height)
                .clipped()
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(Palette.border.opacity(0.6), lineWidth: 0.6)
        }
    }

    private var platformImage: Image {
        #if canImport(UIKit)
        if let image = UIImage(data: data) {
            return Image(uiImage: image)
        }
        #elseif canImport(AppKit)
        if let image = NSImage(data: data) {
            return Image(nsImage: image)
        }
        #endif
        return Image(systemName: "photo")
    }
}

/// Editable tag list block: shows removable pills and an inline field to add the next tag.
struct TagsBlockView: View {
    let tags: [String]
    var onAdd: (String) -> Void
    var onRemove: (String) -> Void

    @State private var input: String = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            if !tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(tags, id: \.self) { tag in
                            HStack(spacing: 4) {
                                Text("#\(tag)")
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundStyle(Palette.mint)
                                Button {
                                    onRemove(tag)
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundStyle(Palette.mintSub)
                                        .frame(width: 15, height: 15)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("移除标签 \(tag)")
                            }
                            .padding(.leading, 9)
                            .padding(.trailing, 5)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Palette.mintSoft.opacity(0.85)))
                            .overlay(Capsule().strokeBorder(Palette.mintBorder.opacity(0.85), lineWidth: 0.6))
                        }
                    }
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "number")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.mutedText)
                TextField("添加标签，回车确认", text: $input)
                    .font(.system(size: 13.5))
                    .foregroundStyle(Palette.foreground)
                    .tint(Palette.mint)
                    .textFieldStyle(.plain)
                    .focused($fieldFocused)
                    .autocorrectionDisabled()
                    .onSubmit { commit() }
                if !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button("添加") { commit() }
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Palette.mint)
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .glassCard(radius: 12, prominence: 0.5, lightweight: true)
        }
    }

    private func commit() {
        let parts = input
            .components(separatedBy: CharacterSet(charactersIn: " ,，#\n\t"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard !parts.isEmpty else { return }
        parts.forEach(onAdd)
        input = ""
    }
}

/// Small circular remove button used on inserted blocks.
struct BlockRemoveButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 8.5, weight: .bold))
                .foregroundStyle(Palette.mutedText)
                .frame(width: 20, height: 20)
                .background(Circle().fill(Color.white.opacity(0.5)))
                .overlay(Circle().strokeBorder(Palette.border.opacity(0.6), lineWidth: 0.6))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("移除这个块")
    }
}
