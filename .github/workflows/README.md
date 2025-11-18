# CI/CD Configuration

This directory contains GitHub Actions workflows for continuous integration and testing.

## Workflows

### `swift-tests.yml` - Swift Unit Tests

**Triggers:**
- Push to `main` or `claude/**` branches (when EncryptedNotes files change)
- Pull requests to `main` (when EncryptedNotes files change)
- Manual dispatch

**Jobs:**

#### 1. Test Job
Runs unit tests on multiple Xcode versions.

**Matrix Strategy:**
- Xcode 15.2
- Xcode 15.4

**Steps:**
1. Checkout code
2. Select Xcode version
3. Show toolchain versions
4. Cache Swift Package Manager dependencies
5. Resolve package dependencies
6. Build the package
7. Run unit tests with code coverage
8. Generate coverage report (LCOV format)
9. Upload coverage to Codecov
10. Post test summary

**Test Command:**
```bash
swift test -v --enable-code-coverage
```

#### 2. Build iOS Job
Validates iOS build (if scheme configured).

**Target:**
- iOS Simulator (iPhone 15, iOS 17.5)

**Note:** This job is set to `continue-on-error` since the Swift Package may need an Xcode project for iOS builds.

#### 3. Build macOS Job
Validates macOS build (if scheme configured).

**Target:**
- macOS platform

**Note:** This job is set to `continue-on-error` for the same reason as iOS.

#### 4. Lint Job
Checks code quality by performing a release build.

**Steps:**
1. Checkout code
2. Select Xcode
3. Build in release configuration
4. Report results

## Local Testing

You can run the same tests locally:

```bash
cd EncryptedNotes

# Resolve dependencies
swift package resolve

# Build
swift build

# Run tests
swift test

# Run with verbose output
swift test -v

# Run with code coverage
swift test --enable-code-coverage

# Generate coverage report
xcrun llvm-cov report \
  .build/debug/EncryptedNotesPackageTests.xctest/Contents/MacOS/EncryptedNotesPackageTests \
  -instr-profile .build/debug/codecov/default.profdata
```

## Cache Strategy

The workflow caches:
- `.build` directory (Swift Package Manager build artifacts)
- `~/Library/Caches/org.swift.swiftpm` (SwiftPM cache)

**Cache Key:** Based on OS, Xcode version, and Package.swift/Package.resolved hashes

This significantly speeds up subsequent runs.

## Code Coverage

Code coverage is:
1. Generated during test execution
2. Exported to LCOV format
3. Uploaded to Codecov (if configured)
4. Available in test summary

**Coverage Files:**
- `.build/debug/codecov/default.profdata` - Raw coverage data
- `coverage.lcov` - LCOV format for Codecov

## Requirements

### GitHub Runner
- **OS:** macOS 14 (Sonoma)
- **Xcode:** 15.2, 15.4
- **Swift:** Included with Xcode

### Repository Secrets (Optional)

For Codecov integration:
- `CODECOV_TOKEN` - Codecov upload token

## Status Badges

Add these to your README.md:

```markdown
![Swift Tests](https://github.com/YOUR_USERNAME/YOUR_REPO/actions/workflows/swift-tests.yml/badge.svg)
```

## Troubleshooting

### Tests Fail Locally but Pass on CI

1. Check Xcode version: `xcodebuild -version`
2. Check Swift version: `swift --version`
3. Clean build: `swift package clean`
4. Reset Package.resolved: `rm Package.resolved && swift package resolve`

### Tests Pass Locally but Fail on CI

1. Check for hardcoded paths
2. Verify test doesn't depend on local files
3. Check timezone/locale differences
4. Ensure tests are deterministic

### Build Jobs Continue on Error

The iOS and macOS build jobs use `continue-on-error: true` because:
1. Swift Packages may need Xcode projects for platform builds
2. Main focus is on unit tests (which work with Swift Package)
3. This prevents false CI failures

To enable strict builds, remove `continue-on-error: true` and configure schemes.

## Future Enhancements

### Planned Improvements

- [ ] Add SwiftLint for code style checks
- [ ] Add UI tests (requires Xcode project)
- [ ] Test on multiple iOS versions
- [ ] Add performance benchmarks
- [ ] Generate HTML coverage reports
- [ ] Slack/Discord notifications
- [ ] Automatic version bumping
- [ ] Release automation

### Additional Platforms

- [ ] Build for iPadOS specifically
- [ ] Test on visionOS (when supported)
- [ ] Build for Mac Catalyst

## Performance

**Typical Run Times:**

| Job | Duration (Cold) | Duration (Cached) |
|-----|----------------|-------------------|
| Test (1 Xcode) | ~3-4 min | ~1-2 min |
| Build iOS | ~2-3 min | ~1 min |
| Build macOS | ~2-3 min | ~1 min |
| Lint | ~2-3 min | ~1 min |

**Total Pipeline:** ~5-7 minutes (with cache)

## Maintenance

### Updating Xcode Versions

Edit the matrix in `swift-tests.yml`:

```yaml
matrix:
  xcode:
    - '15.2'
    - '15.4'
    - '16.0'  # Add new versions here
```

### Updating Runner OS

Change `runs-on` value:

```yaml
runs-on: macos-14  # or macos-13, macos-latest
```

Check available runners: https://docs.github.com/en/actions/using-github-hosted-runners/about-github-hosted-runners

## Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Swift Package Manager](https://swift.org/package-manager/)
- [Xcode Command Line Tools](https://developer.apple.com/xcode/)
- [Codecov Documentation](https://docs.codecov.com/)

## Support

If CI fails:
1. Check the workflow run logs
2. Review the test summary
3. Run tests locally with the same Xcode version
4. File an issue with the workflow run URL
