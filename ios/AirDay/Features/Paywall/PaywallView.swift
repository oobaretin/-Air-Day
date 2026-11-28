import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(PaywallViewModel.self) private var paywall
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: AirDayTheme.Spacing.lg) {
                        header
                        featuresList
                            .opacity(paywall.showRedactedPlans ? 0.55 : 1)
                        messageBanner
                        plansSection
                        Color.clear.frame(height: AirDayDesign.Layout.primaryCTAHeight + 40)
                    }
                    .padding(AirDayTheme.Spacing.md)
                }

                bottomActionBar
            }
            .navigationTitle("Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .accessibilityLabel("Close paywall")
                }
            }
            .task {
                await paywall.onAppear()
            }
            .onChange(of: paywall.isPro) { _, unlocked in
                if unlocked {
                    dismiss()
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Air Day Pro")
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            Text("More places, alerts, and a richer widget.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var featuresList: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            featureRow("Up to 5 US places", "Home, work, trail, and more")
            featureRow("Lock Screen widget", "Glance at today’s verdict")
            featureRow("Custom alert rules", "e.g. when AQI exceeds 100")
            featureRow("Weekly summary", "Go / Caution / Stay in over 7 days")
        }
    }

    @ViewBuilder
    private var plansSection: some View {
        if paywall.showRedactedPlans {
            VStack(spacing: AirDayTheme.Spacing.sm) {
                PaywallPlanPlaceholder()
                PaywallPlanPlaceholder()
            }
            .redacted(reason: .placeholder)
            .accessibilityLabel("Loading subscription plans")
        } else if paywall.showEmptyPlans {
            ContentUnavailableView(
                "Prices unavailable",
                systemImage: "cart",
                description: Text("StoreKit didn’t return subscription products yet.")
            )
        } else {
            ForEach(paywall.products, id: \.id) { product in
                if product.id != paywall.recommendedProduct?.id {
                    planCard(product, style: .secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var bottomActionBar: some View {
        VStack(spacing: AirDayTheme.Spacing.sm) {
            if let product = paywall.recommendedProduct, !paywall.showRedactedPlans {
                primaryPurchaseButton(product)
            } else if paywall.showEmptyPlans {
                Button("Retry") {
                    Task { await paywall.reloadProducts() }
                }
                .buttonStyle(.borderedProminent)
                .tint(AirDayTheme.accent)
                .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
                    .accessibilityLabel("Loading plans")
            }

            Button("Restore purchases") {
                Task { await paywall.restore() }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, minHeight: 36)
            .disabled(paywall.purchasingProductID != nil)
            .accessibilityHint("Checks App Store for an existing subscription")
        }
        .padding(.horizontal, AirDayTheme.Spacing.md)
        .padding(.vertical, AirDayTheme.Spacing.sm)
        .background(.ultraThinMaterial)
        .successPulse(trigger: paywall.purchaseSuccessTick)
    }

    private func primaryPurchaseButton(_ product: Product) -> some View {
        Button {
            Task { await paywall.purchase(product) }
        } label: {
            HStack {
                if paywall.purchasingProductID == product.id {
                    ProgressView()
                        .tint(.white)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Start \(product.displayName)")
                            .font(.headline)
                        Text(product.displayPrice)
                            .font(.subheadline)
                    }
                    Spacer()
                    if !reduceMotion {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight, alignment: .leading)
            .padding(.horizontal, AirDayTheme.Spacing.md)
        }
        .buttonStyle(.borderedProminent)
        .tint(AirDayTheme.accent)
        .disabled(paywall.purchasingProductID != nil)
        .accessibilityLabel("Subscribe, \(product.displayName), \(product.displayPrice)")
    }

    private func planCard(_ product: Product, style: PaywallPlanStyle = .secondary) -> some View {
        Button {
            Task { await paywall.purchase(product) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.displayName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(product.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if paywall.purchasingProductID == product.id {
                    ProgressView()
                } else {
                    Text(product.displayPrice)
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
            }
            .padding(AirDayTheme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.minTapTarget)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(paywall.purchasingProductID != nil)
        .accessibilityLabel("\(product.displayName), \(product.displayPrice)")
    }

    @ViewBuilder
    private var messageBanner: some View {
        if let message = paywall.purchaseMessage {
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(AirDayTheme.Spacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
                .accessibilityLabel("Purchase status, \(message)")
        }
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
        .accessibilityElement(children: .combine)
    }
}

private enum PaywallPlanStyle {
    case primary
    case secondary
}

private struct PaywallPlanPlaceholder: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Yearly plan")
                Text("Best value placeholder")
                    .font(.caption)
            }
            Spacer()
            Text("$24.99")
        }
        .padding(AirDayTheme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
    }
}