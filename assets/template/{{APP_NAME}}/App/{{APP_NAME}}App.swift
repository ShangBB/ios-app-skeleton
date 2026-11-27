import SwiftUI

@main
struct {{APP_NAME}}App: App {
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                // The container and the router are the only two objects handed through the
                // environment; a screen that needs anything else asks the container for it.
                .environment(container)
                .environment(container.router)
                // One line makes every view resolve copy and formats in the chosen language.
                .environment(\.locale, container.language.locale)
                .task { container.start() }
        }
    }
}
