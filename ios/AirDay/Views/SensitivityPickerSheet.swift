import SwiftUI
import AirDayCore

struct SensitivityPickerSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    var onChanged: (() -> Void)?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("We tune air-quality and weather thresholds to match how you use the outdoors.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Profile") {
                    ForEach(SensitivityProfile.allCases) { profile in
                        Button {
                            appState.setSensitivity(profile)
                            onChanged?()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(profile.displayName)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(profile.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if appState.sensitivity == profile {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AirDayTheme.accent)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Sensitivity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}