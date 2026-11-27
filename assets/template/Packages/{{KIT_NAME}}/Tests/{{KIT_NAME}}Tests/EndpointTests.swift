import XCTest
import Core

final class EndpointTests: XCTestCase {
    func testDefaultsToGetWithNoBody() throws {
        let endpoint = Endpoint(url: try XCTUnwrap(URL(string: "https://example.com/ping")))
        let request = endpoint.request()

        XCTAssertEqual(request.httpMethod, "GET")
        XCTAssertNil(request.httpBody)
        XCTAssertEqual(request.timeoutInterval, 20)
    }

    func testCarriesMethodHeadersBodyAndTimeout() throws {
        let endpoint = Endpoint(
            url: try XCTUnwrap(URL(string: "https://example.com/items")),
            method: .post,
            headers: ["Content-Type": "application/json"],
            body: Data("{}".utf8),
            timeout: 5
        )
        let request = endpoint.request()

        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertEqual(request.httpBody, Data("{}".utf8))
        XCTAssertEqual(request.timeoutInterval, 5)
    }
}
