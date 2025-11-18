import XCTest
@testable import EncryptedNotes

final class EncryptionTests: XCTestCase {
    func testEncryptionDecryption() throws {
        let manager = EncryptionManager.shared
        let testData = "Hello, World!".data(using: .utf8)!
        let noteId = UUID().uuidString

        // Encrypt
        let encrypted = try manager.encrypt(testData, noteId: noteId)
        XCTAssertNotEqual(encrypted, testData, "Encrypted data should differ from original")

        // Decrypt
        let decrypted = try manager.decrypt(encrypted, noteId: noteId)
        XCTAssertEqual(decrypted, testData, "Decrypted data should match original")

        let decryptedString = String(data: decrypted, encoding: .utf8)
        XCTAssertEqual(decryptedString, "Hello, World!")
    }

    func testDifferentNotesHaveDifferentEncryption() throws {
        let manager = EncryptionManager.shared
        let testData = "Same content".data(using: .utf8)!
        let noteId1 = UUID().uuidString
        let noteId2 = UUID().uuidString

        let encrypted1 = try manager.encrypt(testData, noteId: noteId1)
        let encrypted2 = try manager.encrypt(testData, noteId: noteId2)

        XCTAssertNotEqual(encrypted1, encrypted2, "Same content should encrypt differently for different notes")
    }

    func testDecryptionWithWrongNoteIdFails() throws {
        let manager = EncryptionManager.shared
        let testData = "Secret data".data(using: .utf8)!
        let noteId1 = UUID().uuidString
        let noteId2 = UUID().uuidString

        let encrypted = try manager.encrypt(testData, noteId: noteId1)

        XCTAssertThrowsError(try manager.decrypt(encrypted, noteId: noteId2)) {
            error in
            XCTAssertTrue(error is EncryptionError)
        }
    }

    func testLargeDataEncryption() throws {
        let manager = EncryptionManager.shared
        let largeString = String(repeating: "A", count: 10000)
        let testData = largeString.data(using: .utf8)!
        let noteId = UUID().uuidString

        let encrypted = try manager.encrypt(testData, noteId: noteId)
        let decrypted = try manager.decrypt(encrypted, noteId: noteId)

        XCTAssertEqual(decrypted, testData)
    }

    func testEmptyDataEncryption() throws {
        let manager = EncryptionManager.shared
        let emptyData = Data()
        let noteId = UUID().uuidString

        let encrypted = try manager.encrypt(emptyData, noteId: noteId)
        let decrypted = try manager.decrypt(encrypted, noteId: noteId)

        XCTAssertEqual(decrypted, emptyData)
    }
}
