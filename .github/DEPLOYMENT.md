# Deployment Configuration

This document describes how to set up automated TestFlight deployment via GitHub Actions.

## Prerequisites

1. **Apple Developer Account** with App Store Connect access
2. **App Store Connect** app created
3. **Signing certificates** and **provisioning profiles**
4. **GitHub repository** with secrets configured

## Required GitHub Secrets

Configure these in your GitHub repository settings (Settings → Secrets and variables → Actions):

### Signing Secrets

- `BUILD_CERTIFICATE_BASE64`: Base64-encoded signing certificate (.p12 file)
- `P12_PASSWORD`: Password for the .p12 certificate
- `KEYCHAIN_PASSWORD`: Password for the temporary keychain (can be any strong password)
- `PROVISIONING_PROFILE_BASE64`: Base64-encoded provisioning profile

### App Store Connect Secrets

- `FASTLANE_USER`: Your Apple ID email
- `FASTLANE_PASSWORD`: Apple ID password
- `FASTLANE_APPLE_APPLICATION_SPECIFIC_PASSWORD`: App-specific password from Apple

## Setting Up Secrets

### 1. Export Signing Certificate

On your Mac:

```bash
# Export certificate from Keychain Access
# 1. Open Keychain Access
# 2. Select "My Certificates"
# 3. Right-click on "Apple Distribution: [Your Name]"
# 4. Export as .p12 file with a password

# Convert to base64
base64 -i YourCertificate.p12 | pbcopy
```

Add the output to GitHub secret `BUILD_CERTIFICATE_BASE64`.
Add the password to GitHub secret `P12_PASSWORD`.

### 2. Export Provisioning Profile

```bash
# Find your provisioning profile
cd ~/Library/MobileDevice/Provisioning\ Profiles
ls -la

# Convert to base64
base64 -i YourProfile.mobileprovision | pbcopy
```

Add to GitHub secret `PROVISIONING_PROFILE_BASE64`.

### 3. Create App-Specific Password

1. Go to [appleid.apple.com](https://appleid.apple.com)
2. Sign in with your Apple ID
3. In Security section, under "App-Specific Passwords", click "Generate Password"
4. Name it "GitHub Actions Fastlane"
5. Copy the generated password

Add to GitHub secret `FASTLANE_APPLE_APPLICATION_SPECIFIC_PASSWORD`.

### 4. Configure Fastlane

Edit `fastlane/Appfile`:

```ruby
apple_id ENV["FASTLANE_USER"]
team_id "YOUR_TEAM_ID"  # Find in App Store Connect
app_identifier "com.yourorg.mnemosys"
```

## Deployment Workflows

### Automatic Deployment (Tag Push)

Create and push a beta tag:

```bash
git tag beta/1.0.0-1
git push origin beta/1.0.0-1
```

GitHub Actions will automatically:
1. Build the app
2. Sign with your certificate
3. Upload to TestFlight
4. Notify when ready for testing

### Manual Deployment

1. Go to GitHub → Actions tab
2. Select "Deploy to TestFlight" workflow
3. Click "Run workflow"
4. Select branch and click "Run workflow"

## Local TestFlight Deployment

You can also deploy from your Mac:

```bash
# Ensure fastlane is installed
gem install fastlane

# Deploy to TestFlight
fastlane beta
```

This will:
1. Increment build number
2. Build and sign the app
3. Upload to TestFlight
4. Commit version bump
5. Create git tag
6. Push to remote

## Troubleshooting

### Build Certificate Issues

```bash
# Verify certificate is valid
security find-identity -v -p codesigning
```

### Provisioning Profile Issues

```bash
# List installed profiles
ls ~/Library/MobileDevice/Provisioning\ Profiles

# Verify profile matches bundle ID
fastlane sigh verify
```

### TestFlight Upload Failures

Common causes:
- Invalid bundle identifier
- Missing export compliance
- Incorrect provisioning profile
- Certificate expired

Check the GitHub Actions logs for specific error messages.

### App Store Connect API Issues

If using App Store Connect API instead of credentials:

1. Create API key in App Store Connect
2. Download `.p8` file
3. Add to GitHub secrets:
   - `APP_STORE_CONNECT_API_KEY_ID`
   - `APP_STORE_CONNECT_ISSUER_ID`
   - `APP_STORE_CONNECT_API_KEY_CONTENT`

Update `fastlane/Fastfile` to use API key authentication.

## Security Best Practices

1. **Never commit certificates or profiles** to the repository
2. **Rotate app-specific passwords** regularly
3. **Use environment-specific signing** (different certs for dev/prod)
4. **Enable 2FA** on Apple Developer account
5. **Restrict GitHub secret access** to necessary workflows only

## References

- [GitHub Actions Secrets](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
- [Fastlane Code Signing Guide](https://docs.fastlane.tools/codesigning/getting-started/)
- [App Store Connect API](https://developer.apple.com/documentation/appstoreconnectapi)
