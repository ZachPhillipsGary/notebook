# Contributing to Encrypted Notes

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## Ways to Contribute

### 1. Report Bugs

If you find a bug:

1. Check if it's already reported in Issues
2. Create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - iOS/macOS version and device
   - Xcode version
   - Screenshots if applicable

### 2. Suggest Features

For feature requests:

1. Check the Roadmap in README.md
2. Open an issue with "Feature Request" label
3. Describe the use case and benefit
4. Propose implementation approach if possible

### 3. Submit Code

#### Before Starting

- Open an issue to discuss major changes
- Check for duplicate work in open PRs
- Ensure you can run and test the app

#### Development Setup

1. Fork the repository
2. Clone your fork
3. Follow SETUP.md to configure
4. Create a branch: `git checkout -b feature/your-feature`

#### Code Guidelines

**Swift Style:**
- Follow Swift API Design Guidelines
- Use SwiftLint (configuration coming soon)
- Prefer Swift 5.9+ features
- Use async/await for async operations
- Avoid force unwrapping (!)

**Architecture:**
- Keep Views focused on UI
- Business logic in Models/Managers
- Use dependency injection where appropriate
- Follow existing patterns in codebase

**Security:**
- Never log decrypted content
- Always encrypt before saving
- Use secure coding practices
- Test encryption thoroughly

**Testing:**
- Add unit tests for new features
- Test on iOS, iPadOS, and macOS
- Test sync between devices
- Include error cases

#### Commit Messages

Use conventional commits format:

```
feat: Add export to PDF feature
fix: Resolve crash when deleting note
docs: Update setup instructions
test: Add encryption unit tests
refactor: Simplify CloudKit sync logic
perf: Optimize note list rendering
```

#### Pull Request Process

1. Update README.md if needed
2. Add tests for new features
3. Ensure all tests pass
4. Update documentation
5. Create PR with:
   - Clear description of changes
   - Link to related issue
   - Screenshots for UI changes
   - Breaking changes noted

### 4. Improve Documentation

- Fix typos or unclear instructions
- Add examples or tutorials
- Translate documentation
- Create video walkthroughs

### 5. Test and Review

- Test PRs on different devices
- Review code for security issues
- Provide constructive feedback

## Development Guidelines

### Security Requirements

All contributions must maintain security:

- ✅ All note content must be encrypted
- ✅ Keys must be stored in Keychain
- ✅ No plaintext logs of sensitive data
- ✅ CloudKit data must be encrypted client-side
- ❌ No third-party analytics
- ❌ No telemetry without explicit consent

### Performance Standards

- App launch: < 2 seconds
- Note open: < 500ms
- Sync trigger: < 1 second
- Drawing lag: < 16ms (60fps)

### Accessibility

- Support VoiceOver
- Minimum touch targets: 44x44pt
- Support Dynamic Type
- Sufficient color contrast
- Keyboard navigation (macOS)

### Localization

- Use NSLocalizedString for all user-facing text
- Support RTL languages
- Test with different locales

## Code Review Criteria

Reviewers will check:

1. **Functionality**: Does it work as intended?
2. **Security**: Any security vulnerabilities?
3. **Performance**: Any performance regressions?
4. **Code Quality**: Readable, maintainable code?
5. **Tests**: Adequate test coverage?
6. **Documentation**: Updated docs?
7. **Breaking Changes**: Backward compatible?

## Release Process

1. Version bump in project
2. Update CHANGELOG.md
3. Create release tag
4. Build for all platforms
5. Test on TestFlight (iOS)
6. Submit to App Store

## Getting Help

- Read README.md and SETUP.md first
- Search existing issues
- Ask in discussions
- Reach out to maintainers

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Code of Conduct

### Our Pledge

We pledge to make participation in our project a harassment-free experience for everyone.

### Our Standards

**Positive behavior:**
- Respectful and inclusive language
- Welcoming to newcomers
- Accepting constructive criticism
- Focusing on what's best for the community

**Unacceptable behavior:**
- Harassment or discrimination
- Trolling or insulting comments
- Personal or political attacks
- Publishing others' private information
- Other unprofessional conduct

### Enforcement

Violations may result in:
1. Warning
2. Temporary ban
3. Permanent ban

Report issues to project maintainers.

## Recognition

Contributors will be:
- Listed in CONTRIBUTORS.md
- Credited in release notes
- Thanked in project README

Thank you for contributing to Encrypted Notes! 🎉
