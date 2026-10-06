import Foundation
import SwiftUI

nonisolated protocol ImageStoring: Sendable {
    func save(_ data: Data) throws -> UUID
    func load(_ id: UUID) -> Data?
    func delete(_ id: UUID) throws
    func deleteAll() throws
}

nonisolated struct FileImageStore: ImageStoring {
    let directory: URL

    init(directory: URL = FileImageStore.defaultDirectory) {
        self.directory = directory
    }

    static var defaultDirectory: URL {
        URL.applicationSupportDirectory.appending(path: "FitCheck/Images", directoryHint: .isDirectory)
    }

    func save(_ data: Data) throws -> UUID {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let id = UUID()
        try data.write(to: url(for: id), options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        return id
    }

    func load(_ id: UUID) -> Data? {
        try? Data(contentsOf: url(for: id))
    }

    func delete(_ id: UUID) throws {
        let url = url(for: id)
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        try FileManager.default.removeItem(at: url)
    }

    func deleteAll() throws {
        guard FileManager.default.fileExists(atPath: directory.path) else { return }
        try FileManager.default.removeItem(at: directory)
    }

    private func url(for id: UUID) -> URL {
        directory.appending(path: "\(id.uuidString).jpg")
    }
}

nonisolated final class InMemoryImageStore: ImageStoring, @unchecked Sendable {
    private let lock = NSLock()
    private var images: [UUID: Data] = [:]

    func save(_ data: Data) throws -> UUID {
        lock.withLock {
            let id = UUID()
            images[id] = data
            return id
        }
    }

    func load(_ id: UUID) -> Data? {
        lock.withLock { images[id] }
    }

    func delete(_ id: UUID) throws {
        lock.withLock { images[id] = nil }
    }

    func deleteAll() throws {
        lock.withLock { images.removeAll() }
    }

    var count: Int {
        lock.withLock { images.count }
    }
}

extension EnvironmentValues {
    @Entry var imageStore: any ImageStoring = FileImageStore()
}
