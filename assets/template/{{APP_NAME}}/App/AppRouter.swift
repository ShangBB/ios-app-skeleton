import {{KIT_NAME}}
import Observation

@Observable
final class AppRouter {
    var path: [Route] = []

    /// A route onto the screen already on top replaces it instead of stacking a second copy. Tapping
    /// a recommendation opens the same screen with other data; stacked, the way back would lead to
    /// the entry just left rather than to where the trail started.
    func push(_ route: Route) {
        if path.last?.screen == route.screen {
            path[path.count - 1] = route
            return
        }

        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
