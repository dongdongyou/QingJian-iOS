import SwiftUI

@main
struct QingJianApp: App {
    var body: some Scene {
        #if os(macOS)
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
                .frame(minWidth: 420, minHeight: 640)
        }
        .defaultSize(width: 480, height: 880)
        #else
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
        }
        #endif
    }
}
