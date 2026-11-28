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
