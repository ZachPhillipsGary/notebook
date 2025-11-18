# Quick Setup Guide

This guide will help you get the Encrypted Notes app running on your devices in under 10 minutes.

## Step 1: Open in Xcode (1 minute)

### Option A: Create New Xcode Project (Recommended)

1. Open **Xcode**
2. **File > New > Project**
3. Choose **Multiplatform > App**
4. Settings:
   - Product Name: `EncryptedNotes`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **Core Data**
   - Include Tests: ✅

5. Click **Next** and save

### Option B: Open Package Directly

```bash
cd EncryptedNotes
open Package.swift
```

## Step 2: Add Source Files (2 minutes)

### If Using New Project:

1. Delete the default ContentView.swift
2. Drag all files from `Sources/EncryptedNotes/` into your project
3. Ensure "Copy items if needed" is checked
4. Select all targets when prompted

### File Structure Should Look Like:

```
EncryptedNotes/
├── EncryptedNotesApp.swift
├── Models/
├── Encryption/
├── Sync/
├── Views/
├── Utilities/
└── Resources/
```

## Step 3: Configure CloudKit (3 minutes)

### Enable iCloud Capability

1. Select **EncryptedNotes** project in navigator
2. Select **EncryptedNotes** target
3. Click **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **iCloud**
6. Check ☑️ **CloudKit**
7. Click **+** to add container
8. Enter: `iCloud.com.[yourname].encryptednotes`
9. Click **OK**

### Enable Background Modes

1. Click **+ Capability** again
2. Add **Background Modes**
3. Check ☑️ **Remote notifications**

### Update Code with Your Container ID

Replace `iCloud.com.encryptednotes.app` with your container ID in:

**DataController.swift** (line ~15):
```swift
description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
    containerIdentifier: "iCloud.com.[yourname].encryptednotes" // Your ID here
)
```

**CloudKitSyncManager.swift** (line ~17):
```swift
container = CKContainer(identifier: "iCloud.com.[yourname].encryptednotes") // Your ID here
```

## Step 4: Configure Signing (2 minutes)

1. Stay in **Signing & Capabilities** tab
2. Select your **Team** in dropdown
3. Ensure **Automatically manage signing** is checked
4. Change **Bundle Identifier** if needed: `com.[yourname].encryptednotes`

## Step 5: Add Dependencies (1 minute)

### If Using Swift Package:

Dependencies are already in `Package.swift`.

### If Using Xcode Project:

1. **File > Add Package Dependencies**
2. Enter URL: `https://github.com/gonzalezreal/swift-markdown-ui`
3. Version: **2.0.0** or later
4. Click **Add Package**
5. Add to target: **EncryptedNotes**

## Step 6: Build and Run (1 minute)

### For iOS/iPadOS:

1. Select **iPhone** or **iPad** simulator
2. Press **⌘R** or click **Run** button
3. Wait for build to complete
4. Sign in to iCloud when prompted (Settings app)

### For macOS:

1. Select **My Mac** destination
2. Press **⌘R**
3. Grant permissions when prompted

## Step 7: Test on Real Device (Optional)

### iOS/iPadOS Device:

1. Connect device via USB
2. Select your device in destination selector
3. Press **⌘R**
4. On first run, go to **Settings > General > VPN & Device Management**
5. Trust your developer certificate
6. Return to home screen and launch app

### Test Apple Pencil (iPad only):

1. Create a **Canvas** note
2. Use Apple Pencil to draw
3. Drawing should be smooth and pressure-sensitive

## Verification Checklist

After setup, verify these features work:

- [ ] Create a markdown note
- [ ] Edit and preview markdown
- [ ] Create a canvas note (iPad)
- [ ] Search notes
- [ ] Mark note as favorite
- [ ] Delete a note
- [ ] Sync between devices (install on 2+ devices)

## Common Issues and Fixes

### Issue: "No such module 'MarkdownUI'"

**Fix**: Ensure swift-markdown-ui package is added (see Step 5)

### Issue: Build fails with CloudKit errors

**Fix**:
1. Check you're signed in to iCloud in Xcode
2. Verify container ID matches in all files
3. Try cleaning build folder: **Shift+⌘K**

### Issue: Notes not syncing between devices

**Fix**:
1. Ensure both devices are signed into the same iCloud account
2. Check Settings > [Your Name] > iCloud > iCloud Drive is ON
3. Wait up to 30 seconds for initial sync
4. Try manual sync with refresh button

### Issue: "Keychain access denied" or encryption errors

**Fix**:
1. Reset simulator: **Device > Erase All Content and Settings**
2. On real device, try reinstalling app
3. Check device is unlocked (Keychain requires this)

### Issue: Can't run on real device

**Fix**:
1. Ensure device is registered in developer portal
2. Trust developer certificate in device Settings
3. Check provisioning profile includes device

### Issue: PencilKit not working

**Fix**:
1. Only works on real iPad with Apple Pencil
2. In simulator, use trackpad/mouse as substitute
3. Ensure iPad is paired with Apple Pencil

## Testing Multi-Device Sync

### Setup Two Devices:

1. **iPhone**: Install and run the app
2. **iPad**: Install and run the app
3. Sign in to same iCloud account on both

### Test Sync:

1. On iPhone: Create note "Test from iPhone"
2. Wait 5-10 seconds
3. On iPad: Pull down to refresh
4. Note should appear
5. Edit on iPad
6. Changes should appear on iPhone

### Test Encryption:

1. Create a note with sensitive text
2. Open **CloudKit Dashboard**: https://icloud.developer.apple.com/dashboard
3. Select your container
4. Browse records
5. View note content - should see encrypted Data, not plain text

## Performance Tips

### For Best Experience:

- Use iOS 17+, macOS 14+ for latest features
- Real devices perform better than simulators
- iPad Pro with Apple Pencil 2 for best drawing experience
- Fast internet connection for initial sync
- Keep notes under 500KB for fast sync

### If App Feels Slow:

1. Reduce number of notes (archive old ones)
2. Clear derived data: `~/Library/Developer/Xcode/DerivedData`
3. Restart device
4. Check for iOS/macOS updates

## Next Steps

Once everything works:

1. **Customize**: Change app name, icon, colors
2. **Extend**: Add features from roadmap (README.md)
3. **Deploy**: Submit to App Store (requires paid developer account)
4. **Share**: Fork and improve the project

## Getting Help

If you're stuck:

1. Re-read this guide carefully
2. Check README.md for detailed info
3. Review Apple's CloudKit documentation
4. Search Stack Overflow for specific errors
5. File an issue on GitHub with:
   - Xcode version
   - iOS/macOS version
   - Exact error message
   - Steps to reproduce

## Success!

If you've completed all steps, you now have a fully functional encrypted notes app with real-time sync across all your Apple devices!

Try these next:
- Create markdown notes with rich formatting
- Draw sketches on iPad with Apple Pencil
- Search your notes
- Test offline mode (airplane mode)
- Export notes (upcoming feature)

---

**Time to complete**: ~10 minutes
**Difficulty**: Intermediate
**Requirements**: Xcode, Apple Developer Account, iCloud
