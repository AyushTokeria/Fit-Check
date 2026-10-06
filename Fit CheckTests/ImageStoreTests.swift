import Foundation
import Testing
@testable import Fit_Check

struct ImageStoreTests {

    private func makeTemporaryStore() -> (FileImageStore, URL) {
        let directory = FileManager.default.temporaryDirectory.appending(path: "FitCheckTests-\(UUID().uuidString)")
        return (FileImageStore(directory: directory), directory)
    }

    private func sampleData(_ byte: UInt8 = 7) -> Data {
        Data(repeating: byte, count: 64)
    }

    @Test func aSavedImageCanBeLoadedBack() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let id = try store.save(sampleData())
        #expect(store.load(id) == sampleData())
    }

    @Test func eachSaveGetsItsOwnID() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let first = try store.save(sampleData(1))
        let second = try store.save(sampleData(2))
        #expect(first != second)
        #expect(store.load(first) == sampleData(1))
        #expect(store.load(second) == sampleData(2))
    }

    @Test func loadingAnUnknownIDGivesNothing() {
        let (store, _) = makeTemporaryStore()
        #expect(store.load(UUID()) == nil)
    }

    @Test func deletingRemovesOnlyThatImage() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let keep = try store.save(sampleData(1))
        let remove = try store.save(sampleData(2))
        try store.delete(remove)
        #expect(store.load(remove) == nil)
        #expect(store.load(keep) == sampleData(1))
    }

    @Test func deletingSomethingThatIsNotThereIsFine() throws {
        let (store, _) = makeTemporaryStore()
        try store.delete(UUID())
    }

    @Test func deleteAllRemovesEveryImageAndIsRepeatable() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let ids = try (0..<3).map { try store.save(sampleData(UInt8($0))) }
        try store.deleteAll()
        #expect(ids.allSatisfy { store.load($0) == nil })
        try store.deleteAll()
        let again = try store.save(sampleData())
        #expect(store.load(again) == sampleData())
    }

    @Test func theMemoryStoreBehavesTheSame() throws {
        let store = InMemoryImageStore()
        let id = try store.save(sampleData())
        #expect(store.load(id) == sampleData())
        #expect(store.count == 1)
        try store.delete(id)
        #expect(store.load(id) == nil)
        _ = try store.save(sampleData())
        try store.deleteAll()
        #expect(store.count == 0)
        try store.delete(UUID())
    }

    @Test func theDefaultFolderIsInsideApplicationSupport() {
        let path = FileImageStore.defaultDirectory.path
        #expect(path.contains("Application Support"))
        #expect(path.hasSuffix("FitCheck/Images"))
    }

}
