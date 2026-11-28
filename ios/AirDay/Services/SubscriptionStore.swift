import Foundation
import StoreKit

@MainActor
final class SubscriptionStore: ObservableObject {
    static let monthlyID = "airday.pro.monthly"
    static let yearlyID = "airday.pro.yearly"
    static let productIDs = [monthlyID, yearlyID]

    @Published private(set) var products: [Product] = []
    @Published private(set) var isLoadingProducts = false
    @Published private(set) var productsLoadFinished = false
    @Published private(set) var isProUnlocked = false
    @Published private(set) var purchaseMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { await listenForTransactions() }
    }

    deinit {
        updatesTask?.cancel()
    }

    func loadProducts() async {
        isLoadingProducts = true
        productsLoadFinished = false
        defer {
            isLoadingProducts = false
            productsLoadFinished = true
        }
        do {
            let loaded = try await Product.products(for: Self.productIDs)
            products = loaded.sorted { $0.price < $1.price }
            if loaded.isEmpty {
                purchaseMessage = "No prices loaded. Use the AirDay scheme with StoreKit file Configuration.storekit (Run → Options), or add products in App Store Connect on a device build."
            } else {
                if purchaseMessage?.contains("No prices loaded") == true {
                    purchaseMessage = nil
                }
            }
        } catch {
            purchaseMessage = "Could not load subscription options: \(error.localizedDescription)"
        }
    }

    func refreshEntitlements() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if Self.productIDs.contains(transaction.productID) {
                unlocked = true
            }
        }
        let changed = isProUnlocked != unlocked
        isProUnlocked = unlocked
        if changed {
            WidgetDataWriter.applyProStatusOnly(isPro: unlocked)
        }
    }

    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await refreshEntitlements()
                    purchaseMessage = "Thanks for supporting Air Day Pro."
                }
            case .userCancelled:
                break
            case .pending:
                purchaseMessage = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            purchaseMessage = error.localizedDescription
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshEntitlements()
        purchaseMessage = isProUnlocked ? "Pro restored." : "No active subscription found."
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            guard case .verified(let transaction) = result else { continue }
            await transaction.finish()
            await refreshEntitlements()
        }
    }
}