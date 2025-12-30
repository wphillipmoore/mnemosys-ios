# MNEMOSYS iOS

iOS thin client for the MNEMOSYS system - a SwiftUI-based mobile interface to the database-first Python backend.

## Architecture Overview

This is a **thin client** application. All business logic resides in the `mnemosys-core` backend. The iOS app is responsible for:

- User interface and interaction
- API communication with the backend
- Local data caching (when implemented)
- Native iOS features (notifications, etc.)

### Core Principle

**Separation of concerns**: UI and presentation logic live here. Business logic and data validation live in the backend.

## Project Structure

```
mnemosys-ios/
├── MnemosysApp/                # Main application
│   ├── App/                    # App entry point and root views
│   │   ├── MnemosysApp.swift   # SwiftUI App struct
│   │   └── ContentView.swift   # Main content view
│   ├── Features/               # Feature-based organization
│   ├── Services/               # API client and services
│   │   ├── APIClient.swift     # Core API client
│   │   └── AppConfiguration.swift  # Environment configuration
│   ├── Models/                 # Data models (mirror backend)
│   └── Resources/              # Assets, plists, etc.
├── MnemosysAppTests/           # Unit tests
├── MnemosysAppUITests/         # UI tests
├── fastlane/                   # Deployment automation
│   ├── Fastfile                # Fastlane lanes
│   └── Appfile                 # App configuration
├── .github/workflows/          # CI/CD
│   └── ci.yml                  # GitHub Actions workflow
└── docs/decisions/             # Architectural Decision Records
```

## Technology Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Minimum iOS**: 17.0
- **Architecture**: MVVM with thin client pattern
- **Networking**: URLSession (native)
- **Testing**: XCTest
- **CI/CD**: GitHub Actions
- **Deployment**: Fastlane

## Prerequisites

- macOS 13.0 or later
- Xcode 15.0 or later
- Apple Developer account (for device testing and deployment)
- Fastlane (optional, for deployment automation)

## Getting Started

### Initial Setup (First Time Only)

Since this repository was bootstrapped on Linux, you'll need to create the Xcode project on macOS:

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd mnemosys-ios
   ```

2. **Create Xcode project**:
   - Open Xcode
   - File → New → Project
   - Select "iOS App"
   - Product Name: `MnemosysApp`
   - Organization Identifier: `com.example.mnemosys` (update as needed)
   - Interface: SwiftUI
   - Language: Swift
   - Save in the repository root (alongside this README)

3. **Add existing files to project**:
   - Drag the `MnemosysApp/` folder into the Xcode project navigator
   - Drag the `MnemosysAppTests/` folder for test target
   - Ensure "Copy items if needed" is unchecked
   - Add to appropriate targets

4. **Configure build settings**:
   - Set minimum deployment target to iOS 17.0
   - Configure signing with your Apple Developer account

5. **Verify build**:
   ```bash
   xcodebuild -project MnemosysApp.xcodeproj -scheme MnemosysApp build
   ```

### Daily Development

1. **Open project**:
   ```bash
   open MnemosysApp.xcodeproj
   ```

2. **Run on simulator**:
   - Select a simulator from the scheme menu
   - Press Cmd+R to build and run

3. **Run tests**:
   ```bash
   # Via Xcode: Cmd+U
   # Via command line:
   xcodebuild test -project MnemosysApp.xcodeproj -scheme MnemosysApp -destination 'platform=iOS Simulator,name=iPhone 15'
   ```

4. **Run SwiftLint**:
   ```bash
   # Install if needed
   brew install swiftlint

   # Run linter
   swiftlint
   ```

## Configuration

The app uses different configurations for different environments:

- **Development**: Points to `http://localhost:8000` (local backend)
- **Testing**: Same as development
- **Production**: Points to production backend (configure in `AppConfiguration.swift`)

Environment is automatically selected based on build configuration (Debug/Release).

## API Client

The `APIClient` actor provides type-safe, async/await networking:

```swift
let config = AppConfiguration.current
let client = config.makeAPIClient()

// Example usage
let response: SomeModel = try await client.request("/endpoint")
```

All API calls:
- Use async/await for concurrency
- Return strongly-typed models
- Handle errors with `APIError`
- Use ISO 8601 date encoding/decoding

## Testing

### Unit Tests

Located in `MnemosysAppTests/`:

```bash
# Run all tests
xcodebuild test -project MnemosysApp.xcodeproj -scheme MnemosysApp

# Or use fastlane
fastlane test
```

### UI Tests

Located in `MnemosysAppUITests/`:

```bash
xcodebuild test -project MnemosysApp.xcodeproj -scheme MnemosysApp -only-testing:MnemosysAppUITests
```

## Deployment

### TestFlight (Beta)

```bash
# Ensure fastlane is installed
gem install fastlane

# Deploy to TestFlight
fastlane beta
```

This will:
1. Increment build number
2. Build the app
3. Upload to TestFlight
4. Commit version bump
5. Tag the release
6. Push to remote

### App Store (Production)

```bash
fastlane release
```

This will:
1. Increment version number
2. Build the app
3. Upload to App Store Connect
4. Commit version bump
5. Tag the release
6. Push to remote

**Note**: You'll need to manually submit for review in App Store Connect.

## CI/CD

GitHub Actions automatically:
- Builds the app on every push
- Runs tests
- Runs SwiftLint for code quality

See `.github/workflows/ci.yml` for details.

## Code Style

- Follow Swift API Design Guidelines
- Use SwiftLint for consistency (`.swiftlint.yml`)
- Prefer value types (structs) over reference types (classes)
- Use `async/await` for asynchronous code
- Keep view models and views separate
- All public APIs should have documentation comments

## Contributing

1. Create a feature branch from `main`
2. Make your changes
3. Ensure tests pass and SwiftLint is clean
4. Submit a pull request

## Backend Connection

This app connects to the `mnemosys-core` backend. Ensure the backend is running:

```bash
# In the mnemosys-core repository
cd /path/to/mnemosys-core
python scripts/dev/bootstrap_db.py
# Start your API server here
```

## Future Enhancements

- [ ] Add authentication and session management
- [ ] Implement offline support with local caching
- [ ] Add push notifications
- [ ] Implement biometric authentication
- [ ] Add widget support
- [ ] Add watchOS companion app

## Troubleshooting

### Build Failures

- Ensure you're using Xcode 15.0+
- Clean build folder: Cmd+Shift+K
- Reset package caches: File → Packages → Reset Package Caches

### Signing Issues

- Verify your Apple Developer account in Xcode preferences
- Check bundle identifier matches your provisioning profile
- Try automatic signing first, then manual if needed

### CI Failures

- Check that Xcode version in `.github/workflows/ci.yml` matches your local version
- Ensure all tests pass locally first
- Verify SwiftLint passes: `swiftlint lint`

## References

- [Backend Repository](https://github.com/your-org/mnemosys-core)
- [iOS Architecture Decision](docs/decisions/0001-ios-structure.md)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Fastlane Documentation](https://docs.fastlane.tools)

## License

[Your License Here]
