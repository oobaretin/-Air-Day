import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var purchasingProductID: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
                    Text("Air Day Pro")
                        .font(.largeTitle.bold())

                    featureRow("Up to 5 US places", "Home, work, trail, and more")
                    featureRow("Lock Screen widget", "Glance at today’s verdict")
                    featureRow("Custom alert rules", "e.g. when AQI exceeds 100")
                    featureRow("Weekly summary", "Go / Caution / Stay in over 7 days")

                    productsSection

                    if let message = appState.subscriptionStore.purchaseMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Button("Restore purchases") {
                        Task { await appState.subscriptionStore.restore() }
                    }
                    .font(.footnote)
                    .disabled(purchasingProductID != nil)
                }
                .padding()
            }
            .navigationTitle("Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .task {
                await appState.subscriptionStore.loadProducts()
            }
        }
    }

    @ViewBuilder
    private var productsSection: some View {
        let store = appState.subscriptionStore
        if store.isLoadingProducts && store.products.isEmpty {
            ProgressView("Loading plans…")
                .frame(maxWidth: .infinity)
                .padding()
        } else if store.products.isEmpty {
            VStack(spacing: AirDayTheme.Spacing.sm) {
                ContentUnavailableView(
                    "Prices unavailable",
                    systemImage: "cart",
                    description: Text("StoreKit didn’t return subscription products yet.")
                )
                Button("Retry") {
                    Task { await store.loadProducts() }
                }
                .buttonStyle(.borderedProminent)
                .tint(AirDayTheme.accent)
            }
        } else {
            ForEach(store.products, id: \.id) { product in
                Button {
                    Task { await purchase(product) }
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(product.displayName)
                                .font(.headline)
                            Text(product.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if purchasingProductID == product.id {
                            ProgressView()
                        } else {
                            Text(product.displayPrice)
                                .font(.headline)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(purchasingProductID != nil)
            }
        }
    }

    private func purchase(_ product: Product) async {
        purchasingProductID = product.id
        defer { purchasingProductID = nil }
        await appState.subscriptionStore.purchase(product)
    }

    private func featureRow(_ title: String, _ subtitle: String) -> some View {
        HStack(alignment: .top, spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(AirDayTheme.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}