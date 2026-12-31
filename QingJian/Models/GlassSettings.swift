import Foundation
import Combine

/// User-adjustable transparency of the Liquid Glass surfaces (0.15 = clearest, 1.0 = frostiest).
@MainActor
final class GlassSettings: ObservableObject {
    static let key = "glassOpacity"
    static let defaultValue: Double = 0.62

    @Published var opacity: Double {
        didSet {
            let clamped = min(max(opacity, 0.15), 1.0)
            if clamped != opacity { opacity = clamped }
            UserDefaults.standard.set(opacity, forKey: Self.key)
        }
    }

    init() {
        if let saved = UserDefaults.standard.object(forKey: Self.key) as? Double {
            opacity = min(max(saved, 0.15), 1.0)
        } else {
            opacity = Self.defaultValue
        }
    }
}
