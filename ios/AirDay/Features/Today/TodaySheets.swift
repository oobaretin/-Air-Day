import SwiftUI
import AirDayCore

struct TodayPlacePickerSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(appState.savedLocations) { location in
                Button {
                    appState.selectLocation(location.id)
                    AirDayHaptics.selection()
                    Task {
                        await appState.refreshForecast(force: true)
                        dismiss()
                    }
                } label: {
                    HStack {
                        Text(location.displayName)
                        Spacer()
                        if appState.selectedLocationID == location.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(AirDayTheme.accent)
                        }
                    }
                }
                .frame(minHeight: AirDayDesign.Layout.minTapTarget)
            }
            .navigationTitle("Your places")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Manage") {
                        dismiss()
                        appState.mainTab = .places
                    }
                }
            }
        }
    }
}

struct TodayVerdictWhySheet: View {
    let verdict: OutdoorVerdict
    let reasons: [VerdictReason]
    let profile: SensitivityProfile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Profile: \(profile.displayName)")
                    Text(profile.subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Factors") {
                    ForEach(reasons.indices, id: \.self) { index in
                        let reason = reasons[index]
                        Label(reason.message, systemImage: icon(for: reason.kind))
                    }
                }
            }
            .navigationTitle(verdict.displayTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func icon(for kind: VerdictReason.Kind) -> String {
        switch kind {
        case .airQuality: return "aqi.medium"
        case .temperature: return "thermometer.medium"
        case .precipitation: return "cloud.rain"
        case .missingData: return "questionmark.circle"
        }
    }
}