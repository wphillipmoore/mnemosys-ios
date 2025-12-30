import XCTest
@testable import MnemosysApp

final class AppConfigurationTests: XCTestCase {
    func testDevelopmentConfiguration() {
        let config = AppConfiguration.development
        XCTAssertEqual(config.environment, .development)
        XCTAssertEqual(config.apiBaseURL.absoluteString, "http://localhost:8000")
    }

    func testTestingConfiguration() {
        let config = AppConfiguration.testing
        XCTAssertEqual(config.environment, .testing)
        XCTAssertEqual(config.apiBaseURL.absoluteString, "http://localhost:8000")
    }

    func testProductionConfiguration() {
        let config = AppConfiguration.production
        XCTAssertEqual(config.environment, .production)
        XCTAssertTrue(config.apiBaseURL.scheme == "https")
    }

    func testMakeAPIClient() {
        let config = AppConfiguration.development
        let client = config.makeAPIClient()
        XCTAssertNotNil(client)
    }
}
