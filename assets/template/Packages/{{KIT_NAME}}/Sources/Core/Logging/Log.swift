import Foundation

/// The only place the app prints. Debug builds log in Simplified Chinese so local triage reads the
/// same way the task notes do; release builds compile the call away entirely.
public enum Log {
    public enum Channel: String, Sendable {
        case app = "应用"
        case network = "网络"
        case location = "定位"
        case camera = "相机"
        case media = "媒体"
        case storage = "存储"
        case ads = "广告"
        case notification = "通知"
    }

    public static func debug(
        _ message: String,
        channel: Channel = .app,
        file: String = #fileID,
        line: Int = #line
    ) {
        #if DEBUG
        let name = file.split(separator: "/").last.map(String.init) ?? file
        print("[\(channel.rawValue)][\(name):\(line)] \(message)")
        #endif
    }
}
