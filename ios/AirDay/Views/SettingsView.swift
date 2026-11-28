import SwiftUI
import AirDayCore

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section("Plan") {
                    HStack {
                        Text("Current plan")
                        Spacer()
                        Text(appState.isPro ? "Pro" : "Free")
                            .foregroundStyle(.secondary)
                    }
                    if !appState.isPro {
                        Button("Upgrade to Pro") { showPaywall = true }
                    } else {
                        Button("Manage subscription") {
                            if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                                UIApplication.shared.open(url)
                            }
                        }
                        NavigationLink("Alert rules") {
                            AlertRulesView()
                        }
                        NavigationLink("Weekly summary") {
                            WeeklySummaryView()
                        }
                    }
                }

                if !appState.isPro {
                    Section {
                        NavigationLink("Alert rules") {
                            AlertRulesView()
                        }
                    } footer: {
                        Text("Custom AQI alerts are part of Air Day Pro.")
                    }
                }

                Section("Sensitivity") {
                    Picker("Profile", selection: sensitivityBinding) {
                        ForEach(SensitivityProfile.allCases) { profile in
                            Text(profile.displayName).tag(profile)
                        }
                    }
                    .onChange(of: appState.sensitivity) { _, _ in
                        Task { await appState.refreshForecast(force: true) }
                    }
                    Text(appState.sensitivity.subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Legal") {
                    NavigationLink("Privacy") { LegalTextView(title: "Privacy", text: privacyText) }
                    NavigationLink("Terms & disclaimer") { LegalTextView(title: "Disclaimer", text: disclaimerText) }
                }

                Section {
                    Text("Air Day uses Open-Meteo for weather and US air quality. Data may be inaccurate or delayed. This app does not provide medical advice.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                #if DEBUG
                Section("Developer") {
                    Button("Reset onboarding", role: .destructive) {
                        appState.resetOnboarding()
                    }
                }
                #endif
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var sensitivityBinding: Binding<SensitivityProfile> {
        Binding(
            get: { appState.sensitivity },
            set: { appState.setSensitivity($0) }
        )
    }

    private let privacyText = """
    Air Day stores your saved places, sensitivity profile, and cached forecasts on your device. Location is sent only to Open-Meteo to fetch weather and air quality. We do not sell your data.
    """

    private let disclaimerText = """
    Air Day helps you decide whether outdoor activity may be comfortable based on public weather and air quality data. It is not medical advice and does not replace guidance from a healthcare professional. Always use your own judgment, especially if you have asthma or other health conditions.
    """
}

struct LegalTextView: View {
    let title: String
    let text: String

    var body: some View {
        ScrollView {
            Text(text)
                .padding()
        }
        .navigationTitle(title)
    }
}