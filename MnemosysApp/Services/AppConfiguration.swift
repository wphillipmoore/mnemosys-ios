import Foundation

/// Application configuration management
/// Mirrors the environment semantics from mnemosys-core (dev/test/production)
struct AppConfiguration {
    let environment: Environment
    let apiBaseURL: URL

    enum Environment: String {
        case development
        case testing
        case production

        var description: String {
            rawValue.capitalized
        }
    }

    /// Returns the current configuration based on build settings
    static var current: AppConfiguration {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }

    /// Development configuration
    static let development = AppConfiguration(
        environment: .development,
        apiBaseURL: URL(string: "http://localhost:8000")!
    )

    /// Testing configuration
    static let testing = AppConfiguration(
        environment: .testing,
        apiBaseURL: URL(string: "http://localhost:8000")!
    )

    /// Production configuration
    static let production = AppConfiguration(
        environment: .production,
        // TODO: Replace with actual production URL when backend is deployed
        apiBaseURL: URL(string: "https://api.mnemosys.example.com")!
    )

    /// Create an API client for this configuration
    func makeAPIClient() -> APIClient {
        APIClient(baseURL: apiBaseURL)
    }
}
