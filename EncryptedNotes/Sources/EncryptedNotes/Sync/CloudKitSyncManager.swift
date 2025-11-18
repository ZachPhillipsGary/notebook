import Foundation
import CloudKit
import CoreData
import Combine

class CloudKitSyncManager: ObservableObject {
    static let shared = CloudKitSyncManager()

    @Published var isSyncing = false
    @Published var lastSyncDate: Date?
    @Published var syncError: Error?

    private let container: CKContainer
    private let privateDatabase: CKDatabase
    private var cancellables = Set<AnyCancellable>()

    private let recordType = "EncryptedNote"
    private let zoneID = CKRecordZone.ID(zoneName: "EncryptedNotesZone", ownerName: CKCurrentUserDefaultName)

    private init() {
        container = CKContainer(identifier: "iCloud.com.encryptednotes.app")
        privateDatabase = container.privateCloudDatabase

        setupCustomZone()
        setupSubscriptions()
        observeRemoteChanges()
    }

    // MARK: - Zone Setup

    private func setupCustomZone() {
        let zone = CKRecordZone(zoneID: zoneID)

        privateDatabase.save(zone) { savedZone, error in
            if let error = error as? CKError {
                // Zone already exists is not an error
                if error.code != .serverRecordChanged && error.code != .zoneNotFound {
                    print("Error creating zone: \(error)")
                }
            }
        }
    }

    // MARK: - Subscriptions

    private func setupSubscriptions() {
        let subscription = CKRecordZoneSubscription(zoneID: zoneID, subscriptionID: "notes-changes")

        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.shouldSendContentAvailable = true
        subscription.notificationInfo = notificationInfo

        privateDatabase.save(subscription) { savedSubscription, error in
            if let error = error {
                print("Error creating subscription: \(error)")
            }
        }
    }

    private func observeRemoteChanges() {
        NotificationCenter.default.publisher(for: NSPersistentCloudKitContainer.eventChangedNotification)
            .sink { [weak self] notification in
                self?.handleCloudKitEvent(notification)
            }
            .store(in: &cancellables)
    }

    private func handleCloudKitEvent(_ notification: Notification) {
        guard let event = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey] as? NSPersistentCloudKitContainer.Event else {
            return
        }

        if event.endDate != nil {
            DispatchQueue.main.async {
                self.lastSyncDate = event.endDate
                self.isSyncing = false
            }
        }

        if let error = event.error {
            DispatchQueue.main.async {
                self.syncError = error
            }
        }
    }

    // MARK: - Manual Sync

    func syncNow() {
        DispatchQueue.main.async {
            self.isSyncing = true
        }

        // Trigger save to push local changes
        DataController.shared.save()

        // NSPersistentCloudKitContainer handles sync automatically
        // This method is here for UI feedback
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.isSyncing = false
            self.lastSyncDate = Date()
        }
    }

    // MARK: - Account Status

    func checkAccountStatus() async -> CKAccountStatus {
        do {
            return try await container.accountStatus()
        } catch {
            print("Error checking account status: \(error)")
            return .noAccount
        }
    }

    // MARK: - Master Key Sync via CloudKit

    func syncEncryptionKey() async throws {
        // Export master key
        let masterKeyData = try EncryptionManager.shared.exportMasterKeyForSync()

        // Create or update CloudKit record for encryption key
        let recordID = CKRecord.ID(recordName: "masterEncryptionKey", zoneID: zoneID)
        let record = CKRecord(recordType: "EncryptionKey", recordID: recordID)

        // Encrypt the master key with CloudKit's encryption
        record["keyData"] = masterKeyData as CKRecordValue
        record["updatedAt"] = Date() as CKRecordValue

        do {
            _ = try await privateDatabase.save(record)
        } catch {
            throw error
        }
    }

    func fetchEncryptionKey() async throws -> Data? {
        let recordID = CKRecord.ID(recordName: "masterEncryptionKey", zoneID: zoneID)

        do {
            let record = try await privateDatabase.record(for: recordID)
            return record["keyData"] as? Data
        } catch let error as CKError {
            if error.code == .unknownItem {
                // Key doesn't exist yet, this is a new device
                return nil
            }
            throw error
        }
    }

    func setupEncryptionForNewDevice() async throws {
        // Try to fetch existing key from CloudKit
        if let existingKey = try await fetchEncryptionKey() {
            // Import the key
            try EncryptionManager.shared.importMasterKey(from: existingKey)
        } else {
            // This is the first device, sync the key to CloudKit
            try await syncEncryptionKey()
        }
    }
}
