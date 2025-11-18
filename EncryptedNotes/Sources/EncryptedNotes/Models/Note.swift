import Foundation
import CoreData
import CloudKit

@objc(Note)
public class Note: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var encryptedContent: Data
    @NSManaged public var createdAt: Date
    @NSManaged public var modifiedAt: Date
    @NSManaged public var noteType: String // "markdown" or "canvas"
    @NSManaged public var encryptedDrawingData: Data?
    @NSManaged public var isFavorite: Bool
    @NSManaged public var recordName: String?

    // Encryption key stored in Keychain (not in Core Data)
    private static let encryptionService = "com.encryptednotes.encryption"

    var decryptedContent: String {
        get {
            do {
                let decrypted = try EncryptionManager.shared.decrypt(encryptedContent, noteId: id.uuidString)
                return String(data: decrypted, encoding: .utf8) ?? ""
            } catch {
                print("Failed to decrypt content: \(error)")
                return ""
            }
        }
        set {
            do {
                let data = newValue.data(using: .utf8) ?? Data()
                encryptedContent = try EncryptionManager.shared.encrypt(data, noteId: id.uuidString)
                modifiedAt = Date()
            } catch {
                print("Failed to encrypt content: \(error)")
            }
        }
    }

    var decryptedDrawingData: Data? {
        get {
            guard let encryptedData = encryptedDrawingData else { return nil }
            do {
                return try EncryptionManager.shared.decrypt(encryptedData, noteId: id.uuidString)
            } catch {
                print("Failed to decrypt drawing data: \(error)")
                return nil
            }
        }
        set {
            guard let data = newValue else {
                encryptedDrawingData = nil
                return
            }
            do {
                encryptedDrawingData = try EncryptionManager.shared.encrypt(data, noteId: id.uuidString)
                modifiedAt = Date()
            } catch {
                print("Failed to encrypt drawing data: \(error)")
            }
        }
    }

    override public func awakeFromInsert() {
        super.awakeFromInsert()
        id = UUID()
        createdAt = Date()
        modifiedAt = Date()
        title = "New Note"
        encryptedContent = Data()
        noteType = "markdown"
        isFavorite = false
    }

    static func create(in context: NSManagedObjectContext, title: String = "New Note", type: String = "markdown") -> Note {
        let note = Note(context: context)
        note.title = title
        note.noteType = type
        note.decryptedContent = ""
        return note
    }
}

extension Note {
    static var fetchRequest: NSFetchRequest<Note> {
        NSFetchRequest<Note>(entityName: "Note")
    }

    static func allNotesFetchRequest() -> NSFetchRequest<Note> {
        let request = fetchRequest
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Note.modifiedAt, ascending: false)
        ]
        return request
    }

    static func favoriteNotesFetchRequest() -> NSFetchRequest<Note> {
        let request = fetchRequest
        request.predicate = NSPredicate(format: "isFavorite == YES")
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Note.modifiedAt, ascending: false)
        ]
        return request
    }
}
