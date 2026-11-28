import Combine
import Foundation
import Observation
import StoreKit

@MainActor
@Observable
final class PaywallViewModel {
    private(set) var products: [Product] = []
    private(set) var isLoadingProducts = false
    private(set) var productsLoadFinished = false
    private(set) var purchaseMessage: String?
    private(set) var purchasingProductID: String?
    private(set) var purchaseSuccessTick = 0

    private let appState: AppState
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        appState.subscriptionStore.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.syncFromStore() }
            .store(in: &cancellables)
        syncFromStore()
    }

    var showRedactedPlans: Bool {
        products.isEmpty && (isLoadingProducts || !productsLoadFinished)
    }

    var showEmptyPlans: Bool {
        products.isEmpty && productsLoadFinished && !isLoadingProducts
    }

    var recommendedProduct: Product? {
        products.first { $0.id == SubscriptionStore.yearlyID } ?? products.last
    }

    var secondaryProduct: Product? {
        products.first { $0.id == SubscriptionStore.monthlyID }
    }

    var isPro: Bool { appState.isPro }

    func syncFromStore() {
        let store = appState.subscriptionStore
        products = store.products
        isLoadingProducts = store.isLoadingProducts
        productsLoadFinished = store.productsLoadFinished
        purchaseMessage = store.purchaseMessage
    }

    func onAppear() async {
        let start = Date()
        await appState.subscriptionStore.loadProducts()
        syncFromStore()
        let elapsed = Date().timeIntervalSince(start)
        if elapsed < 0.18 {
            try? await Task.sleep(for: .milliseconds(180))
            syncFromStore()
        }
    }

    func reloadProducts() async {
        await appState.subscriptionStore.loadProducts()
        syncFromStore()
        AirDayHaptics.light()
    }

    func purchase(_ product: Product) async {
        purchasingProductID = product.id
        AirDayHaptics.light()
        defer { purchasingProductID = nil }
        await appState.subscriptionStore.purchase(product)
        syncFromStore()
        if appState.isPro {
            purchaseSuccessTick += 1
            AirDayHaptics.success()
        }
    }

    func restore() async {
        AirDayHaptics.light()
        await appState.subscriptionStore.restore()
        syncFromStore()
        if appState.isPro {
            purchaseSuccessTick += 1
            AirDayHaptics.success()
        }
    }
}