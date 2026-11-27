import {{KIT_NAME}}
import SwiftUI

struct RootView: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        NavigationStack(path: $router.path) {
            HomeScreen()
                .navigationDestination(for: Route.self, destination: destination)
        }
        .tint(AppColor.brand)
    }

    /// One `case` per route, with no `default`: a new route cannot ship without naming its screen.
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .placeholder:
            PlaceholderScreen()
        }
    }
}
