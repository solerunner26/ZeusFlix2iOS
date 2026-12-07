import SwiftUI

struct SettingsSecurityView: View {
    @Environment(AppState.self) private var appState
    @Environment(ProgressStore.self) private var progressStore

    @State private var tmdbTokenInput = ""
    @State private var streamTokenInput = ""
    @State private var feedURLInput = KeychainStore.shared.loadCustomFeedURL() ?? ""
    @State private var statusBanner: (title: String, subtitle: String)?

    var body: some View {
        @Bindable var state = appState

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let banner = statusBanner {
                        SoftNotificationBanner(
                            icon: "bell.fill",
                            title: banner.title,
                            subtitle: banner.subtitle
                        ) {
                            withAnimation(.snappy(duration: 0.2)) {
                                statusBanner = nil
                            }
                        }
                    }

                    // Appearance & Language (Soft / System)
                    VStack(alignment: .leading, spacing: 14) {
                        SoftSectionHeader("settings.language_section", rawText: "LANGUAGE")

                        Picker("settings.language_label", selection: $state.language) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName).tag(lang)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(18)
                    .softCard(cornerRadius: 22, elevation: 7)

                    // Keychain Credentials
                    VStack(alignment: .leading, spacing: 14) {
                        SoftSectionHeader("settings.keychain_section", rawText: "KEYCHAIN CREDENTIALS")

                        SecureField("settings.tmdb_token", text: $tmdbTokenInput)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(ZeusTheme.insetField, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        SecureField("settings.stream_token", text: $streamTokenInput)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(ZeusTheme.insetField, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        TextField("settings.feed_url", text: $feedURLInput)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.URL)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(ZeusTheme.insetField, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        HStack(spacing: 12) {
                            Button("settings.save_keychain") {
                                saveCredentials()
                            }
                            .buttonStyle(SoftPillButtonStyle(variant: .primary))

                            Button("settings.clear_tokens") {
                                clearCredentials()
                            }
                            .buttonStyle(SoftPillButtonStyle(variant: .secondary))
                        }
                    }
                    .padding(18)
                    .softCard(cornerRadius: 22, elevation: 7)

                    // Local Data & Security Summary
                    VStack(alignment: .leading, spacing: 14) {
                        SoftSectionHeader("settings.data_section", rawText: "LOCAL DATA & SECURITY")

                        HStack {
                            Text("settings.transport_security")
                                .foregroundStyle(ZeusTheme.charcoal)
                            Spacer()
                            Text("HTTPS Only")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ZeusTheme.cobalt)
                        }

                        Divider().overlay(ZeusTheme.hairline)

                        HStack {
                            Text("settings.target_devices")
                                .foregroundStyle(ZeusTheme.charcoal)
                            Spacer()
                            Text("iPad mini & iPhone")
                                .font(.subheadline)
                                .foregroundStyle(ZeusTheme.muted)
                        }

                        Button("settings.clear_progress") {
                            progressStore.clearProgress()
                            withAnimation(.snappy(duration: 0.25)) {
                                statusBanner = (
                                    "You're all set!",
                                    "Watch progress history has been cleared."
                                )
                            }
                        }
                        .buttonStyle(SoftPillButtonStyle(variant: .secondary))
                    }
                    .padding(18)
                    .softCard(cornerRadius: 22, elevation: 7)
                }
                .padding()
            }
            .background(ZeusTheme.ivory.ignoresSafeArea())
            .navigationTitle("tab.settings")
        }
    }

    private func saveCredentials() {
        do {
            if !tmdbTokenInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                try KeychainStore.shared.saveTMDBToken(tmdbTokenInput)
                tmdbTokenInput = ""
            }
            if !streamTokenInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                try KeychainStore.shared.saveStreamToken(streamTokenInput)
                streamTokenInput = ""
            }
            try KeychainStore.shared.saveCustomFeedURL(feedURLInput)
            withAnimation(.snappy(duration: 0.25)) {
                statusBanner = (
                    "You're all set!",
                    "Your changes have been saved securely in iOS Keychain."
                )
            }
            Task { await appState.loadCatalog(force: true) }
        } catch {
            withAnimation(.snappy(duration: 0.25)) {
                statusBanner = ("Error", error.localizedDescription)
            }
        }
    }

    private func clearCredentials() {
        do {
            try KeychainStore.shared.clearAllTokens()
            feedURLInput = ""
            withAnimation(.snappy(duration: 0.25)) {
                statusBanner = (
                    "Tokens cleared",
                    "All Keychain credentials have been removed."
                )
            }
            Task { await appState.loadCatalog(force: true) }
        } catch {
            withAnimation(.snappy(duration: 0.25)) {
                statusBanner = ("Error", error.localizedDescription)
            }
        }
    }
}
