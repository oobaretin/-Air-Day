import SwiftUI

struct PlacesAddZipSheet: View {
    @Environment(PlacesViewModel.self) private var places
    @Environment(\.dismiss) private var dismiss
    @State private var zip = ""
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
                        .disabled(places.isAdding || zip.trimmingCharacters(in: .whitespaces).count < 5)
                }
            }
            .disabled(places.isAdding)
            .overlay {
                if places.isAdding {
                    ProgressView()
                        .accessibilityLabel("Adding place")
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func addZip() async {
        errorMessage = nil
        do {
            try await places.addZIP(zip)
            dismiss()
        } catch let error as LocationError {
            errorMessage = error.localizedDescription
            if case .limitReached = error {
                showPaywall = true
            }
        } catch let error as LocationGeocodeError {
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = places.addError ?? error.localizedDescription
            if let addError = places.addError, addError.contains("limit") {
                showPaywall = true
            }
        }
    }
}