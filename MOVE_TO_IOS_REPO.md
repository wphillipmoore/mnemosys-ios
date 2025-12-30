# Instructions for Moving iOS Bootstrap Code

This directory contains the complete iOS app bootstrap code that needs to be moved to the `mnemosys-ios` repository.

## Background

Due to session authorization limitations, the iOS code could not be pushed directly to `mnemosys-ios` from the conversation where it was created. This temporary location in `mnemosys-core` preserves the work.

## What to Do in the New Conversation

**Step 1: Start a fresh conversation with Claude Code**
- This ensures the session has authorization for `mnemosys-ios`

**Step 2: Extract and push the code**

Give Claude these instructions:

```
The iOS bootstrap code for mnemosys-ios is temporarily stored in
mnemosys-core branch `claude/ios-bootstrap-temp-XXS7i` under the
`temp-ios-bootstrap/` directory.

Please:
1. Clone/fetch the mnemosys-core repository
2. Checkout branch `claude/ios-bootstrap-temp-XXS7i`
3. Copy contents of `temp-ios-bootstrap/` to a fresh mnemosys-ios repo
4. Push to `mnemosys-ios` repository on branch `claude/bootstrap-ios-app-XXS7i`
5. Verify it's on GitHub
6. Clean up: delete branch `claude/ios-bootstrap-temp-XXS7i` from mnemosys-core
```

## What's Included

All 19 files needed for the iOS app:
- SwiftUI app structure (MnemosysApp/)
- API client and configuration (Services/)
- Unit tests (MnemosysAppTests/)
- CI/CD workflows (GitHub Actions + Fastlane)
- Complete documentation (README, DEVELOPMENT, DEPLOYMENT)
- Architectural Decision Record (ADR 0001)

## Original Commit

The code was originally committed as:
- Commit: `c10ed4f`
- Message: "Initial iOS app structure for MNEMOSYS thin client"

## DO NOT MERGE

**This branch should NEVER be merged into mnemosys-core develop/main.**
It's purely a temporary transport mechanism.

Delete it once the code is successfully in `mnemosys-ios`.
