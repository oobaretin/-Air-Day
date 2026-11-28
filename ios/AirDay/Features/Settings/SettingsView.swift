import SwiftUI
import UIKit
import AirDayCore

struct SettingsView: View {
    @Environment(SettingsViewModel.self) private var settings
    @EnvironmentObject private var appState: AppState
    @State private var showPaywall = false
    @State private var showSensitivity = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: AirDayTheme.Spacing.lg) {
                        planCard
                        if settings.isPro {
                            proToolsSection
                        }
                        secondarySection
                        dataNote
                        #if DEBUG
                        developerSection
                        #endif
                        Color.clear.frame(height: AirDayDesign.Layout.primaryCTAHeight + 32)
                    }
                    .padding(AirDayTheme.Spacing.md)
                }

                primaryBottomBar
            }
            .navigationTitle("Settings")
            .navigationDestination(isPresented: $showSensitivity) {
                SettingsSensitivityView()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            Text(settings.isPro ? "Air Day Pro" : "Air Day Free")
                .font(.title2.bold())
            Text(settings.planSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if settings.isPro {
                Label("Notifications \(settings.notificationsEnabled ? "on" : "off")", systemImage: "bell.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Label("\(settings.savedPlaceCount) saved place", systemImage: "mappin.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AirDayTheme.Spacing.md)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

  @ViewBuilder
    private var proToolsSection: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.xs) {
            Text("Pro features")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
            NavigationLink {
                SettingsAlertRulesView()
            } label: {
                settingsRow(title: "Alert rules", subtitle: "AQI thresholds", symbol: "bell.badge")
            }
            NavigationLink {
                WeeklySummaryView()
            } label: {
                settingsRow(title: "Weekly summary", subtitle: "Last 7 days", symbol: "calendar")
            }
            Button {
                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                    UIApplication.shared.open(url)
                }
            } label: {
                settingsRow(title: "Manage subscription", subtitle: "App Store", symbol: "creditcard")
            }
            .buttonStyle(.plain)
        }
        .opacity(0.95)
    }

    private var secondarySection: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.xs) {
            Text("More")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)

            Button {
                showSensitivity = true
            } label: {
                HStack {
                    settingsRow(
                        title: "Sensitivity",
                        subtitle: settings.sensitivity.displayName,
                        symbol: "figure.run"
                    )
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
            .buttonStyle(.plain)
            .frame(minHeight: AirDayDesign.Layout.minTapTarget)

            NavigationLink {
                SettingsLegalTextView(title: "Privacy", text: SettingsLegalCopy.privacy)
            } label: {
                settingsRow(title: "Privacy", subtitle: "On-device data", symbol: "hand.raised")
            }

            NavigationLink {
                SettingsLegalTextView(title: "Disclaimer", text: SettingsLegalCopy.disclaimer)
            } label: {
                settingsRow(title: "Terms & disclaimer", subtitle: "Not medical advice", symbol: "doc.text")
            }
        }
        .opacity(0.88)
    }

    private func settingsRow(title: String, subtitle: String, symbol: String) -> some View {
        HStack(spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: symbol)
                .frame(width: 28)
                .foregroundStyle(AirDayTheme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    private var dataNote: some View {
        Text("Open-Meteo weather and US AQI. Data may be delayed. Not medical advice.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
    }

    #if DEBUG
    private var developerSection: some View {
        Button("Reset onboarding", role: .destructive) {
            settings.resetOnboarding()
        }
        .font(.footnote)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    #endif

    private var primaryBottomBar: some View {
        Group {
            if settings.isPro {
                NavigationLink {
                    SettingsAlertRulesView()
                } label: {
                    Text(settings.primaryActionTitle)
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
                }
                .buttonStyle(.borderedProminent)
                .tint(AirDayTheme.accent)
            } else {
                Button {
                    showPaywall = true
                    AirDayHaptics.light()
                } label: {
                    Text(settings.primaryActionTitle)
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
                }
                .buttonStyle(.borderedProminent)
                .tint(AirDayTheme.accent)
            }
        }
        .padding(.horizontal, AirDayTheme.Spacing.md)
        .padding(.bottom, AirDayTheme.Spacing.sm)
        .background(.ultraThinMaterial)
    }
}

/// Dedicated screen so Settings stays one primary CTA on the hub.
struct SettingsSensitivityView: View {
    @Environment(SettingsViewModel.self) private var settings

    var body: some View {
        List {
            Section {
                ForEach(SensitivityProfile.allCases) { profile in
                    Button {
                        settings.setSensitivity(profile)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(profile.displayName)
                                    .foregroundStyle(.primary)
                                Text(profile.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if settings.sensitivity == profile {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AirDayTheme.accent)
                            }
                        }
                    }
                }
            } footer: {
                Text("Changing profile refreshes Today’s verdict.")
            }
        }
        .navigationTitle("Sensitivity")
        .navigationBarTitleDisplayMode(.inline)
    }
}