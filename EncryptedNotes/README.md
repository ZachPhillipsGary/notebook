# Encrypted Notes

[![Swift Tests](https://github.com/ZachPhillipsGary/notebook/actions/workflows/swift-tests.yml/badge.svg)](https://github.com/ZachPhillipsGary/notebook/actions/workflows/swift-tests.yml)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20iPadOS%20%7C%20macOS-blue.svg)](https://developer.apple.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A SwiftUI-based notes application with end-to-end encryption and real-time sync across iOS, iPadOS, and macOS. Features include markdown editing, canvas drawing with Apple Pencil support, and seamless iCloud synchronization.

## Features

### 🔒 End-to-End Encryption
- **CryptoKit Integration**: Uses AES-GCM encryption for all note content
- **Per-Note Encryption Keys**: Each note has a unique derived key from a master key
- **Secure Key Storage**: Master encryption key stored in iOS/macOS Keychain
- **CloudKit Key Sync**: Encryption keys securely synced across devices via iCloud

### ☁️ Real-Time Sync
- **CloudKit Integration**: Automatic sync across all your Apple devices
- **NSPersistentCloudKitContainer**: Seamless Core Data + CloudKit integration
- **Conflict Resolution**: Automatic merge handling for concurrent edits
- **Offline Support**: Full functionality when offline, syncs when connection restored

### 📝 Markdown Support
- **Rich Text Editing**: Full markdown syntax support
- **Live Preview**: Switch between edit and preview modes
- **Quick Formatting**: Toolbar buttons for common markdown formatting
- **Syntax Highlighting**: Beautiful rendering of markdown content

### 🎨 Canvas Drawing
- **Apple Pencil Support**: Full pressure sensitivity and tilt support on iPad
- **PencilKit Integration**: Native drawing experience
- **Auto-Save**: Drawings automatically saved and synced
- **Encrypted Storage**: Canvas data is encrypted like text notes

### 🖥️ Multi-Platform
- **iOS Support**: iPhone with optimized mobile interface
- **iPadOS Support**: Split-view navigation and Apple Pencil integration
- **macOS Support**: Full native macOS experience with keyboard shortcuts
- **Adaptive UI**: Interface adapts to each platform's conventions

## Architecture

### Components

```
EncryptedNotes/
├── Sources/
│   └── EncryptedNotes/
│       ├── EncryptedNotesApp.swift      # Main app entry point
│       ├── Models/
│       │   ├── DataController.swift     # Core Data + CloudKit setup
│       │   └── Note.swift              # Note entity with encryption
│       ├── Encryption/
│       │   └── EncryptionManager.swift  # CryptoKit encryption logic
│       ├── Sync/
│       │   └── CloudKitSyncManager.swift # CloudKit sync coordination
│       ├── Views/
│       │   ├── ContentView.swift        # Main navigation
│       │   ├── NoteListView.swift       # Notes list with search
│       │   ├── NoteDetailView.swift     # Note detail router
│       │   ├── MarkdownNoteView.swift   # Markdown editor/preview
│       │   └── CanvasNoteView.swift     # Canvas drawing view
│       ├── Utilities/
│       │   ├── PlatformAdaptive.swift   # Cross-platform utilities
│       │   └── Extensions.swift         # Helper extensions
│       └── Resources/
│           └── EncryptedNotes.xcdatamodeld # Core Data model
└── Tests/
    └── EncryptedNotesTests/
        └── EncryptionTests.swift        # Unit tests
```

### Security Architecture

1. **Master Key Generation**: On first launch, a 256-bit AES key is generated and stored in Keychain
2. **Note Key Derivation**: Each note's encryption key is derived using HKDF from the master key + note ID
3. **Data Encryption**: Note content encrypted with AES-GCM (authenticated encryption)
4. **CloudKit Transport**: Encrypted data synced via CloudKit (CloudKit can't decrypt)
5. **Multi-Device**: Master key synced to new devices via CloudKit on first setup

## Setup Instructions

### Prerequisites

- Xcode 15.0 or later
- macOS 14.0 (Sonoma) or later for development
- iOS 17.0+ / iPadOS 17.0+ / macOS 14.0+ for running the app
- Apple Developer Account (for CloudKit and code signing)

### 1. Open in Xcode

Since this is a Swift Package, you need to create an Xcode project wrapper:

```bash
cd EncryptedNotes
open Package.swift
```

Alternatively, create a new Xcode project:

1. Open Xcode
2. Create new **Multiplatform App** project
3. Name it "EncryptedNotes"
4. Choose SwiftUI interface and Swift language
5. Copy all files from `Sources/EncryptedNotes/` to your project

### 2. Configure CloudKit

1. **Select your project** in Xcode navigator
2. Select your **target** > **Signing & Capabilities**
3. **Add capability**: iCloud
4. Enable **CloudKit**
5. Create container: `iCloud.com.encryptednotes.app` (or use your own identifier)
6. Enable **Background Modes** capability
7. Check **Remote notifications**

### 3. Update Bundle Identifier

Update the CloudKit container identifier in:
- `DataController.swift` line 15
- `CloudKitSyncManager.swift` line 17
- `EncryptedNotes.entitlements`

Replace `iCloud.com.encryptednotes.app` with your container ID.

### 4. Configure Code Signing

1. Select your **Development Team** in Signing & Capabilities
2. Ensure **Automatically manage signing** is enabled
3. Update bundle identifier to match your team

### 5. Add Core Data Model

If creating a new project:
1. Add `EncryptedNotes.xcdatamodeld` to your project
2. Ensure it's included in target membership
3. Or recreate the model in Xcode with the Note entity

### 6. Build and Run

1. Select your target device/simulator
2. Press **⌘R** to build and run
3. Sign in to iCloud when prompted
4. Grant CloudKit permissions

### 7. Test Multi-Device Sync

1. Build and install on multiple devices (iPhone, iPad, Mac)
2. Sign in to the same iCloud account on all devices
3. Create a note on one device
4. Watch it appear on other devices (may take a few seconds)

## Usage

### Creating Notes

- **iOS/iPadOS**: Tap the "+" button in the toolbar
- **macOS**: Press ⌘N or click "New Note"
- Choose between **Markdown** or **Canvas** note type

### Markdown Editing

1. Select a markdown note
2. Tap/click "Edit" to enter edit mode
3. Use toolbar buttons for quick formatting:
   - **Bold** (`**text**`)
   - *Italic* (`*text*`)
   - Headings (`# Heading`)
   - Lists (`- item`)
   - Checkboxes (`- [ ] task`)
   - Code (`` `code` ``)
4. Tap "Preview" to see rendered markdown

### Canvas Drawing

1. Create or select a canvas note
2. On iPad: Use Apple Pencil or finger to draw
3. On Mac: Use mouse or trackpad
4. Use the tool picker to select pen, pencil, marker, or eraser
5. Drawings auto-save and sync across devices

### Search

- Use the search bar to find notes by title or content
- Search works on decrypted content (secure and fast)

### Favorites

- Swipe left on a note (iOS/iPadOS) or right-click (macOS)
- Select "Favorite" to mark important notes
- Starred notes appear at the top with a ⭐ icon

## Security Considerations

### What's Encrypted

✅ Note content (text)
✅ Canvas drawing data
✅ Note metadata (title, timestamps stored in CloudKit)

### What's NOT Encrypted

❌ Note count
❌ Sync metadata
❌ CloudKit record IDs

### Threat Model

**Protected Against:**
- iCloud/CloudKit access by Apple or third parties
- Device theft (Keychain protected by device passcode)
- Network interception

**NOT Protected Against:**
- Compromised device with unlocked Keychain
- Malware running on device
- User's iCloud password compromise (master key sync)

### Best Practices

1. **Use Strong Device Passcode**: Keychain security depends on device lock
2. **Enable Two-Factor Authentication**: Protect your Apple ID
3. **Keep Devices Updated**: Security patches are critical
4. **Review Logged-In Devices**: Remove old devices from Apple ID

## Development

### Running Tests

```bash
swift test
```

Or in Xcode:
1. Press ⌘U to run all tests
2. Tests validate encryption/decryption logic

### Adding Dependencies

Edit `Package.swift` to add new dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/...", from: "1.0.0"),
]
```

### Debugging CloudKit

Enable CloudKit debugging in scheme:
1. Edit Scheme > Run > Arguments
2. Add launch argument: `-com.apple.CoreData.CloudKitDebug 1`

### Custom Markdown Rendering

Markdown rendering uses [swift-markdown-ui](https://github.com/gonzalezreal/swift-markdown-ui).

Customize themes in `MarkdownNoteView.swift`:

```swift
Markdown(content)
    .markdownTheme(.gitHub) // Change theme here
```

## Troubleshooting

### Notes Not Syncing

1. Check iCloud sign-in: Settings > [Your Name] > iCloud
2. Verify iCloud Drive is enabled
3. Check network connection
4. Look for CloudKit quota errors in Console.app
5. Try manual sync with refresh button

### Encryption Errors

1. Check Keychain access permissions
2. Try logging out and back into iCloud
3. Delete and reinstall app (will lose local notes!)

### Build Errors

1. Ensure you're using Xcode 15+
2. Clean build folder (Shift+⌘K)
3. Delete derived data
4. Update package dependencies

### Performance Issues

1. Large notes (>1MB) may sync slowly
2. Limit canvas complexity for better performance
3. Delete old notes to reduce Core Data size

## Roadmap

### Planned Features

- [ ] Rich text editor (as alternative to markdown)
- [ ] Note attachments (images, files)
- [ ] Folders and tags for organization
- [ ] Note sharing (with encryption for recipients)
- [ ] Export to PDF/HTML
- [ ] Dark mode customization
- [ ] Templates for common note types
- [ ] Handwriting recognition for canvas notes
- [ ] Voice notes with transcription
- [ ] Widget support for quick note access

### Architecture Improvements

- [ ] Background refresh for faster sync
- [ ] Differential sync (only changed data)
- [ ] Compression before encryption
- [ ] Local encryption at rest (encrypted Core Data)
- [ ] Biometric authentication option

## Contributing

This is a reference implementation. Feel free to fork and customize for your needs.

### Code Style

- SwiftUI declarative syntax
- Async/await for asynchronous operations
- MVVM-like architecture (Views + ObservableObjects)
- Protocol-oriented where appropriate

## License

MIT License - see LICENSE file for details

## Credits

Built with:
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) - Apple's declarative UI framework
- [CryptoKit](https://developer.apple.com/documentation/cryptokit) - Apple's cryptography framework
- [CloudKit](https://developer.apple.com/icloud/cloudkit/) - Apple's cloud database
- [PencilKit](https://developer.apple.com/documentation/pencilkit) - Apple's drawing framework
- [swift-markdown-ui](https://github.com/gonzalezreal/swift-markdown-ui) - Markdown rendering

## Support

For issues or questions:
1. Check troubleshooting section above
2. Review Apple's CloudKit documentation
3. File an issue on this repository

## Privacy

- **No telemetry**: This app doesn't collect any usage data
- **No third-party services**: Only uses Apple's iCloud
- **End-to-end encrypted**: Your notes are private
- **Open source**: Audit the code yourself

---

**Note**: This is an educational project demonstrating end-to-end encryption with CloudKit. For production use, consider additional security audits and compliance with data protection regulations.
