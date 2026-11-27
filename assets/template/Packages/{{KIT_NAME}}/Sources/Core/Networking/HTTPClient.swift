import Foundation

public enum HTTPError: Error, Sendable, Equatable {
    case notHTTP
    case status(Int)
}

/// The only door to `URLSession`. Services own their endpoints; this type owns transport, status
/// checking and the fact that a response body is required.
public struct HTTPClient: Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func data(_ endpoint: Endpoint) async throws -> Data {
        let (data, response) = try await session.data(for: endpoint.request())

        guard let http = response as? HTTPURLResponse else {
            Log.debug("响应不是 HTTP：\(endpoint.url.absoluteString)", channel: .network)
            throw HTTPError.notHTTP
        }

        guard (200..<300).contains(http.statusCode) else {
            Log.debug(
                "请求失败 \(http.statusCode)：\(endpoint.url.absoluteString)",
                channel: .network
            )
            throw HTTPError.status(http.statusCode)
        }

        return data
    }

    public func get(_ path: String, from baseURL: URL) async throws -> Data {
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw HTTPError.notHTTP
        }

        return try await data(Endpoint(url: url))
    }
}
