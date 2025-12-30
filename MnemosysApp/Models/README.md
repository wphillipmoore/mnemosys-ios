# Models

This directory contains data models for the MNEMOSYS iOS app.

## Principles

- **Thin Client Architecture**: Models mirror backend data structures
- **No Business Logic**: All business logic resides on the server
- **Codable Conformance**: All models conform to `Codable` for JSON serialization
- **Immutability**: Prefer `let` properties and value types where possible

## Structure

Models are organized by feature/domain:

```
Models/
├── README.md           # This file
└── [future models]     # Domain-specific models as features are added
```

## Example Model

```swift
struct ExampleModel: Codable, Identifiable {
    let id: UUID
    let name: String
    let createdAt: Date
}
```

## Date Handling

All date fields should be `Date` type. The API client uses ISO 8601 date decoding strategy to match the backend's UTC-only time handling.
