import Foundation
import StoreKit

@MainActor
final class ProStoreManager: ObservableObject {
    static let productID = "numerapro_unlock"
    static let trialDurationDays = 7
    private static let trialStartKey = "numera_pro_trial_start"

    @Published private(set) var product: Product?
    @Published private(set) var isProUnlocked: Bool = false
    @Published private(set) var isTrialActive: Bool = true
    @Published private(set) var trialDaysRemaining: Int = ProStoreManager.trialDurationDays
    @Published private(set) var isPurchasing: Bool = false
    @Published var statusMessage: String?
    @Published var errorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        refreshTrialStatus()
        startListeningForTransactions()
    }

    deinit {
        updatesTask?.cancel()
    }

    func bootstrap() async {
        refreshTrialStatus()
        await loadProducts()
        await refreshEntitlements()
    }

    func refreshTrialStatus(now: Date = Date()) {
        let defaults = UserDefaults.standard
        let startDate: Date
        if let saved = defaults.object(forKey: Self.trialStartKey) as? Date {
            startDate = saved
        } else {
            startDate = now
            defaults.set(now, forKey: Self.trialStartKey)
        }

        let trialSeconds = TimeInterval(Self.trialDurationDays * 24 * 60 * 60)
        let elapsed = max(0, now.timeIntervalSince(startDate))
        let remaining = max(0, trialSeconds - elapsed)

        if remaining > 0 {
            isTrialActive = true
            trialDaysRemaining = max(1, Int(ceil(remaining / (24 * 60 * 60))))
        } else {
            isTrialActive = false
            trialDaysRemaining = 0
        }
    }

    func loadProducts() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            product = products.first
        } catch {
            errorMessage = "Unable to load App Store pricing right now."
        }
    }

    func refreshEntitlements() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID,
               transaction.revocationDate == nil {
                unlocked = true
            }
        }
        isProUnlocked = unlocked
    }

    func purchase() async {
        errorMessage = nil
        statusMessage = nil

        if product == nil {
            await loadProducts()
        }
        guard let targetProduct = product else {
            errorMessage = "Product is not available yet. Please try again in a moment."
            return
        }

        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await targetProduct.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    isProUnlocked = true
                    statusMessage = "Numera Pro unlocked! Thank you."
                case .unverified:
                    errorMessage = "Could not verify your App Store purchase."
                }
            case .userCancelled:
                break
            case .pending:
                statusMessage = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func restorePurchases() async {
        errorMessage = nil
        statusMessage = nil
        isPurchasing = true
        defer { isPurchasing = false }

        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if isProUnlocked {
                statusMessage = "Your Numera Pro purchase has been restored."
            } else {
                statusMessage = "No previous Numera Pro purchase was found for this Apple Account."
            }
        } catch {
            errorMessage = "Restore failed: \(error.localizedDescription)"
        }
    }

    private func startListeningForTransactions() {
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    if transaction.productID == ProStoreManager.productID {
                        await self?.refreshEntitlements()
                    }
                }
            }
        }
    }
}
