import {{KIT_NAME}}
import Foundation
import Observation

/// The one place concrete services get built. Screens receive it through the environment, which
/// keeps every `init` out of the view tree and leaves one file to read when wiring changes.
@MainActor
@Observable
final class AppContainer {
    let router = AppRouter()
    let language = LocalizationManager()
    let clock: any ClockProviding = SystemClock()
    let build: AppBuild

    init(bundle: Bundle = .main) {
        build = .current(bundle: bundle)
    }

    /// Called once the first frame is on screen. Anything that needs a live scene — prompts, the
    /// first network refresh — is started from here rather than from a service initialiser.
    func start() {
        Log.debug("启动 \(build.version) (\(build.build))", channel: .app)
    }
}
