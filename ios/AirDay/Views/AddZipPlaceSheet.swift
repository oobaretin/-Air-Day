import SwiftUI

struct AddZipPlaceSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var zip = ""
    @State private var isAdding = false
    @State private var errorMessage: String?
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("5-digit ZIP", text: $zip)
                        .keyboardType(.numberPad)
                        .textContentType(.postalCode)
                } footer: {
                    Text("Uses the same saved-place limit as GPS. Forecasts use the ZIP area center from Apple Maps.")
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Add by ZIP")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { Task { await addZip() } }
                        .disabled(isAdding || zip.trimmingCharacters(in: .whitespaces).count < 5)
                }
            }
            .disabled(isAdding)
            .overlay {
                if isAdding {
                    ProgressView()
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func addZip() async {
        errorMessage = nil
        isAdding = true
        defer { isAdding = false }
        do {
            let (location, label) = try await appState.locationService.geocodeUSPostalCode(zip)
            try appState.addLocation(
                SavedLocation.from(
                    location.coordinate,
                    name: label.displayName,
                    isCurrent: false,
                    addedByPostalCode: true
                )
            )
            appState.selectLocation(appState.savedLocations.last!.id)
            await appState.refreshForecast(force: true)
            appState.mainTab = .today
            dismiss()
        } catch let error as LocationError {
            errorMessage = error.localizedDescription
            if case .limitReached = error {
                showPaywall = true
            }
        } catch let error as LocationGeocodeError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}