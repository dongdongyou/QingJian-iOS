import SwiftUI

@main
struct QingJianApp: App {
    var body: some Scene {
        #if os(macOS)
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
                .frame(minWidth: 760, minHeight: 600)
        }
        .defaultSize(width: 1024, height: 760)
        .windowStyle(.hiddenTitleBar)
        #else
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
        }
        #endif
    }
}
