# Development Guide

Detailed development instructions for MNEMOSYS iOS.

## First-Time Setup on macOS

This repository was bootstrapped on Linux, so the Xcode project must be created manually on macOS.

### 1. Create Xcode Project

1. Open Xcode 15.0+
2. File → New → Project
3. Choose "iOS" → "App"
4. Configure:
   - **Product Name**: `MnemosysApp`
   - **Organization Identifier**: `com.example.mnemosys` (change as needed)
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None
   - **Include Tests**: Yes
5. Save **in the repository root** (same directory as this file)

### 2. Add Existing Source Files

The source files are already in the repository. Add them to your Xcode project:

1. In Xcode's project navigator, right-click on the `MnemosysApp` group
2. Choose "Add Files to 'MnemosysApp'..."
3. Navigate to and select the `MnemosysApp/` folder
4. **Important**: Uncheck "Copy items if needed"
5. Select "Create groups"
6. Add to target: `MnemosysApp`
7. Click "Add"

Repeat for test files:
1. Right-click on `MnemosysAppTests` group
2. Add files from `MnemosysAppTests/` folder
3. Add to target: `MnemosysAppTests`

### 3. Configure Build Settings

1. Select the project in the navigator
2. Select the `MnemosysApp` target
3. Under "General":
   - Set **Minimum Deployments** to iOS 17.0
   - Configure **Bundle Identifier** (e.g., `com.yourorg.mnemosys`)
4. Under "Signing & Capabilities":
   - Select your **Team**
   - Enable **Automatically manage signing**

### 4. Verify Build

```bash
xcodebuild -project MnemosysApp.xcodeproj -scheme MnemosysApp -destination 'platform=iOS Simulator,name=iPhone 15' build
```

If successful, you're ready to develop!

## Daily Development Workflow

### Building and Running

```bash
# Open project
open MnemosysApp.xcodeproj

# Build and run in Xcode (Cmd+R)
# Or via command line:
xcodebuild -project MnemosysApp.xcodeproj -scheme MnemosysApp -destination 'platform=iOS Simulator,name=iPhone 15' build
```

### Running Tests

```bash
# In Xcode: Cmd+U
# Or via command line:
xcodebuild test -project MnemosysApp.xcodeproj -scheme MnemosysApp -destination 'platform=iOS Simulator,name=iPhone 15'

# Or via fastlane:
fastlane test
```

### Code Quality

```bash
# Install SwiftLint (one-time)
brew install swiftlint

# Run linter
swiftlint

# Auto-fix issues (when possible)
swiftlint --fix
```

## Architecture Patterns

### Feature Organization

New features should follow this structure:

```
Features/
└── YourFeature/
    ├── YourFeatureView.swift       # SwiftUI view
    ├── YourFeatureViewModel.swift  # View model (business logic coordinator)
    └── YourFeatureModels.swift     # Feature-specific models (if any)
```

### API Integration

1. **Define Model**: Create model in `Models/` that mirrors backend structure
2. **Add API Method**: Extend `APIClient` with new endpoint method
3. **Create ViewModel**: Coordinate API calls and manage state
4. **Create View**: SwiftUI view that observes ViewModel

Example:

```swift
// 1. Model
struct Item: Codable, Identifiable {
    let id: UUID
    let name: String
}

// 2. API Client Extension
extension APIClient {
    func fetchItems() async throws -> [Item] {
        try await request("/items")
    }
}

// 3. ViewModel
@MainActor
class ItemsViewModel: ObservableObject {
    @Published var items: [Item] = []
    @Published var isLoading = false
    @Published var error: Error?

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func loadItems() async {
        isLoading = true
        defer { isLoading = false }

        do {
            items = try await apiClient.fetchItems()
        } catch {
            self.error = error
        }
    }
}

// 4. View
struct ItemsView: View {
    @StateObject var viewModel: ItemsViewModel

    var body: some View {
        List(viewModel.items) { item in
            Text(item.name)
        }
        .task {
            await viewModel.loadItems()
        }
    }
}
```

## Testing Strategy

### Unit Tests

Test business logic, API client, and view models:

```swift
final class ItemsViewModelTests: XCTestCase {
    func testLoadItemsSuccess() async {
        // Given
        let mockClient = MockAPIClient()
        let viewModel = ItemsViewModel(apiClient: mockClient)

        // When
        await viewModel.loadItems()

        // Then
        XCTAssertEqual(viewModel.items.count, 2)
        XCTAssertFalse(viewModel.isLoading)
    }
}
```

### UI Tests

Test user flows and interactions:

```swift
final class ItemsUITests: XCTestCase {
    func testItemsListDisplaysCorrectly() {
        let app = XCUIApplication()
        app.launch()

        // Verify items appear
        XCTAssertTrue(app.staticTexts["Item 1"].exists)
    }
}
```

## Debugging

### Network Debugging

Enable network logging in debug builds:

```swift
// Add to APIClient init in debug builds
#if DEBUG
let configuration = URLSessionConfiguration.default
configuration.protocolClasses = [NetworkLogger.self] + (configuration.protocolClasses ?? [])
session = URLSession(configuration: configuration)
#endif
```

### SwiftUI Previews

Use previews for rapid UI iteration:

```swift
#Preview {
    ItemsView(viewModel: ItemsViewModel(
        apiClient: MockAPIClient()
    ))
}
```

## Common Tasks

### Adding a New Screen

1. Create view in `Features/FeatureName/`
2. Create corresponding view model
3. Add navigation from existing screen
4. Add tests

### Connecting to Backend

Ensure `mnemosys-core` is running locally:

```bash
cd /path/to/mnemosys-core
python scripts/dev/bootstrap_db.py
# Start your API server
```

The app defaults to `http://localhost:8000` in debug builds.

### Changing API Base URL

Edit `MnemosysApp/Services/AppConfiguration.swift`:

```swift
static let development = AppConfiguration(
    environment: .development,
    apiBaseURL: URL(string: "http://your-backend:8000")!
)
```

## Deployment

### TestFlight Beta

```bash
# Ensure fastlane is set up
gem install fastlane

# Deploy
fastlane beta
```

### App Store Release

```bash
fastlane release
```

See `fastlane/Fastfile` for lane details.

## Troubleshooting

### Xcode Build Errors

```bash
# Clean build folder
xcodebuild clean -project MnemosysApp.xcodeproj -scheme MnemosysApp

# Or in Xcode: Product → Clean Build Folder (Cmd+Shift+K)
```

### SwiftLint Warnings

```bash
# See what's wrong
swiftlint

# Auto-fix
swiftlint --fix

# Disable specific rule temporarily
// swiftlint:disable:next rule_name
```

### Signing Issues

1. Xcode → Preferences → Accounts
2. Add your Apple ID
3. Download manual provisioning profiles (if needed)
4. In project settings, try "Automatically manage signing" first

### Simulator Issues

```bash
# Reset simulator
xcrun simctl erase all

# List available simulators
xcrun simctl list devices
```

## Resources

- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [Swift Concurrency](https://docs.swift.org/swift-book/LanguageGuide/Concurrency.html)
- [Fastlane Documentation](https://docs.fastlane.tools)
- [SwiftLint Rules](https://realm.github.io/SwiftLint/rule-directory.html)
