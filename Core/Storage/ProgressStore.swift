import Foundation
import Observation

@Observable
final class ProgressStore {
    private(set) var progressById: [String: WatchProgress] = [:]

    private let fileURL: URL

    init() {
        let fm = FileManager.default
        let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("ZeusFlix", isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        self.fileURL = folder.appendingPathComponent("watch_progress.json")
        loadFromDisk()
    }

    func progress(for mediaId: String) -> WatchProgress? {
        progressById[mediaId]
    }

    func inProgressIds() -> [String] {
        progressById.values
            .filter { !$0.isCompleted && $0.positionSeconds > 5 }
            .sorted { $0.updatedAt > $1.updatedAt }
            .map(\.mediaId)
    }

    func recordProgress(mediaId: String, position: TimeInterval, duration: TimeInterval) {
        guard !mediaId.isEmpty, position >= 0, duration > 0 else { return }
        let entry = WatchProgress(
            mediaId: mediaId,
            positionSeconds: min(position, duration),
            durationSeconds: duration,
            updatedAt: Date()
        )
        progressById[mediaId] = entry
        saveToDisk()
    }

    func clearProgress() {
        progressById.removeAll()
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([String: WatchProgress].self, from: data) else {
            return
        }
        progressById = decoded
    }

    private func saveToDisk() {
        guard let data = try? JSONEncoder().encode(progressById) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
