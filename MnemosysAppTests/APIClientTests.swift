import XCTest
@testable import MnemosysApp

final class APIClientTests: XCTestCase {
    var apiClient: APIClient!
    var mockSession: URLSession!

    override func setUpWithError() throws {
        try super.setUpWithError()
        // Configure mock session for testing
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolMock.self]
        mockSession = URLSession(configuration: configuration)

        let baseURL = URL(string: "http://localhost:8000")!
        apiClient = APIClient(baseURL: baseURL, session: mockSession)
    }

    override func tearDownWithError() throws {
        apiClient = nil
        mockSession = nil
        try super.tearDownWithError()
    }

    func testHealthCheckSuccess() async throws {
        // Given
        let expectedResponse = HealthResponse(status: "healthy", timestamp: Date())
        URLProtocolMock.mockData = try JSONEncoder().encode(expectedResponse)
        URLProtocolMock.mockResponse = HTTPURLResponse(
            url: URL(string: "http://localhost:8000/health")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        // When
        let response: HealthResponse = try await apiClient.healthCheck()

        // Then
        XCTAssertEqual(response.status, "healthy")
    }
}

// MARK: - Mock URLProtocol

class URLProtocolMock: URLProtocol {
    static var mockData: Data?
    static var mockResponse: HTTPURLResponse?
    static var mockError: Error?

    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override func startLoading() {
        if let error = URLProtocolMock.mockError {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        if let response = URLProtocolMock.mockResponse {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }

        if let data = URLProtocolMock.mockData {
            client?.urlProtocol(self, didLoad: data)
        }

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {
        // Required but no-op for mock
    }
}
