# 0001 — iOS Repository Structure and Thin Client Architecture

## Status
Accepted (v0.1)

## Context

The MNEMOSYS system consists of a database-first Python backend (`mnemosys-core`) and needs a mobile iOS interface. We need to decide:

1. Repository structure (monorepo vs separate repo)
2. iOS architecture pattern (thin vs thick client)
3. Technology choices for iOS development
4. Deployment and CI/CD strategy

The guiding principle from `mnemosys-core` is long-term survivability without original authorship. Boring, explicit structure is preferred over cleverness.

## Decision

### Repository Structure

We adopt a **separate repository** (`mnemosys-ios`) for the iOS application, distinct from `mnemosys-core`.

**Rationale**:
- Clean separation of concerns between backend and mobile
- Independent versioning and release cycles
- Different technology stacks (Python vs Swift)
- Simpler CI/CD (Python tests vs Xcode builds)
- Team scalability (different teams can own different repos)
- Aligns with backend's principle of explicit structure

### Architecture Pattern

We adopt a **thin client architecture**:

- All business logic resides in the backend
- iOS app handles only UI/UX and presentation logic
- API client communicates with backend for all operations
- Models mirror backend data structures
- Minimal local state (caching only, no business rules)

**Rationale**:
- Matches the database-first philosophy of `mnemosys-core`
- Single source of truth for business logic
- Easier to maintain consistency across platforms
- Simpler iOS app (less code, fewer bugs)
- Backend changes don't require app updates for business logic
- Aligns with "explicit contracts" principle from backend

### Technology Choices

- **Language**: Swift (latest stable version)
- **UI Framework**: SwiftUI (declarative, modern, Apple-recommended)
- **Architecture**: MVVM with dependency injection
- **Networking**: URLSession (native, no dependencies)
- **Concurrency**: async/await (Swift native)
- **Testing**: XCTest (native)
- **CI/CD**: GitHub Actions
- **Deployment**: Fastlane

**Rationale**:
- Native tooling preferred over third-party dependencies
- Follows Apple's modern best practices
- Reduces maintenance burden (no dependency updates)
- Matches backend's "minimal dependencies" philosophy
- SwiftUI is the future of iOS development

### Project Structure

```
mnemosys-ios/
├── MnemosysApp/                # Main app (feature-based organization)
│   ├── App/                    # Entry point
│   ├── Features/               # Feature modules
│   ├── Services/               # API client, configuration
│   ├── Models/                 # Data models (mirror backend)
│   └── Resources/              # Assets, plists
├── MnemosysAppTests/           # Unit tests
├── MnemosysAppUITests/         # UI tests
├── fastlane/                   # Deployment automation
├── .github/workflows/          # CI/CD
└── docs/decisions/             # ADRs (mirrors backend pattern)
```

**Rationale**:
- Feature-based organization scales better than type-based
- Mirrors backend's clear separation pattern
- ADRs document architectural decisions (same pattern as backend)
- Tests follow the source structure

### Configuration Management

Environment-aware configuration matching backend's dev/test/production semantics:

```swift
struct AppConfiguration {
    enum Environment { development, testing, production }
    let apiBaseURL: URL
}
```

**Rationale**:
- Mirrors backend's environment separation
- Explicit configuration (no global state)
- Easy to test with different configurations

### Date Handling

All dates use ISO 8601 format and `Date` type to match backend's UTC-only time handling.

**Rationale**:
- Consistency with backend (`mnemosys_core/util/time.py`)
- Avoids timezone confusion
- Explicit contract between client and server

## Consequences

### Positive

- **Clear Boundaries**: Backend owns business logic, iOS owns presentation
- **Independent Evolution**: iOS and backend can evolve at different paces
- **Simpler iOS App**: Less code, easier to maintain
- **Consistent with Backend**: Same architectural principles
- **Modern Stack**: Using latest Apple technologies
- **Minimal Dependencies**: Reduces long-term maintenance burden
- **Testability**: Clear contracts make testing easier

### Negative

- **Network Dependency**: App requires backend connectivity for all operations
- **Potential Latency**: Every operation requires network round-trip
- **Offline Support Complexity**: Offline features require explicit caching layer
- **Xcode Required**: Can't generate Xcode project on Linux (manual step required)

### Mitigations

- **Offline Support**: Can be added with explicit caching layer when needed
- **Latency**: Backend optimization is preferred over client-side logic
- **Xcode Project**: One-time manual setup documented in README

## Notes

This decision is locked at v0.1. Revisions require a new decision record.

## Related Decisions

- Backend repository structure: `mnemosys-core/docs/decisions/0001-repo-structure.md`
- Backend UTC-only time handling: `mnemosys_core/util/time.py`
- Backend environment semantics: `mnemosys_core/config/environments.py`

## Future Considerations

- Offline support strategy (when needed)
- Local caching layer (if needed for performance)
- watchOS companion app (separate ADR)
- Widget extensions (separate ADR)
- Background refresh and notifications (separate ADR)
