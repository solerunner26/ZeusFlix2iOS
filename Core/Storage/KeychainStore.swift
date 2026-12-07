import Foundation
import KeychainAccess

enum KeychainError: LocalizedError {
    case emptyOrInvalidToken

    var errorDescription: String? {
        switch self {
        case .emptyOrInvalidToken:
            return "Token cannot be empty or exceed 512 characters."
        }
    }
}

/// Stores sensitive credentials (API tokens) in the hardware-backed iOS/iPadOS Keychain.
/// Never store secrets in UserDefaults, which is unencrypted application storage.
final class KeychainStore {
    static let shared = KeychainStore()

    private let keychain: Keychain

    private enum Keys {
        static let tmdbReadToken = "zeusflix.tmdb.read_token"
        static let streamAuthToken = "zeusflix.stream.auth_token"
        static let customFeedURL = "zeusflix.catalog.feed_url"
    }

    private init() {
        self.keychain = Keychain(service: "com.solerunner26.zeusflix")
            .accessibility(.afterFirstUnlockThisDeviceOnly)
    }

    func saveTMDBToken(_ rawToken: String) throws {
        let sanitized = try sanitizeToken(rawToken)
        try keychain.set(sanitized, key: Keys.tmdbReadToken)
    }

    func loadTMDBToken() -> String? {
        try? keychain.get(Keys.tmdbReadToken)
    }

    func hasTMDBToken() -> Bool {
        !(loadTMDBToken()?.isEmpty ?? true)
    }

    func deleteTMDBToken() throws {
        try keychain.remove(Keys.tmdbReadToken)
    }

    func saveStreamToken(_ rawToken: String) throws {
        let sanitized = try sanitizeToken(rawToken)
        try keychain.set(sanitized, key: Keys.streamAuthToken)
    }

    func loadStreamToken() -> String? {
        try? keychain.get(Keys.streamAuthToken)
    }

    func hasStreamToken() -> Bool {
        !(loadStreamToken()?.isEmpty ?? true)
    }

    func saveCustomFeedURL(_ rawURL: String) throws {
        let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            try keychain.remove(Keys.customFeedURL)
            return
        }
        guard let url = URL(string: trimmed), url.scheme?.lowercased() == "https" else {
            throw CatalogError.insecureScheme
        }
        try keychain.set(trimmed, key: Keys.customFeedURL)
    }

    func loadCustomFeedURL() -> String? {
        try? keychain.get(Keys.customFeedURL)
    }

    func clearAllTokens() throws {
        try keychain.removeAll()
    }

    private func sanitizeToken(_ value: String) throws -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 512 else {
            throw KeychainError.emptyOrInvalidToken
        }
        return trimmed
    }
}
