import SwiftUI

struct LocationsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showPaywall = false
    @State private var showZipSheet = false
    @State private var addError: String?
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(appState.savedLocations) { location in
                        Button {
                            appState.selectLocation(location.id)
                            Task { await appState.refreshForecast(force: true) }
                            appState.mainTab = .today
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(location.displayName)
                                        .foregroundStyle(.primary)
                                    Text(locationSubtitle(location))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if appState.selectedLocationID == location.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AirDayTheme.accent)
                                }
                            }
                        }
                    }
                    .onDelete(perform: delete)
                } header: {
                    Text("Saved places (\(appState.savedLocations.count)/\(appState.locationLimit))")
                } footer: {
                    Text("Free: 1 place (GPS or ZIP). Pro: up to 5.")
                }

                if !appState.isPro {
                    Section {
                        Button("Unlock up to 5 places with Pro") { showPaywall = true }
                    }
                }

                if let addError {
                    Section {
                        Text(addError).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Places")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Add current location") {
                            Task { await addCurrent() }
                        }
                        .disabled(isAdding)
                        Button("Add by ZIP code…") {
                            showZipSheet = true
                        }
                        .disabled(isAdding)
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(isAdding)
                }
            }
            .sheet(isPresented: $showZipSheet) {
                AddZipPlaceSheet()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func locationSubtitle(_ location: SavedLocation) -> String {
        if location.addedByPostalCode {
            return "ZIP area forecast"
        }
        if location.isCurrentDevice {
            return "Your device location"
        }
        return "GPS coordinates"
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            appState.removeLocation(appState.savedLocations[index])
        }
    }

    private func addCurrent() async {
        addError = nil
        isAdding = true
        defer { isAdding = false }
        do {
            let location = try await appState.locationService.requestLocation()
            let name = await appState.locationService.reverseGeocode(location)
            try appState.addLocation(SavedLocation.from(location.coordinate, name: name, isCurrent: false))
            appState.selectLocation(appState.savedLocations.last!.id)
            await appState.refreshForecast(force: true)
            appState.mainTab = .today
        } catch let error as LocationError {
            addError = error.localizedDescription
            if case .limitReached = error { showPaywall = true }
        } catch {
            addError = error.localizedDescription
        }
    }
}