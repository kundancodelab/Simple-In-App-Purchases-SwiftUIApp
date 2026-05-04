//
//  SubscriptionViewModel.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import StoreKit
import SwiftUI
import Combine
@MainActor
class SubscriptionViewModel: ObservableObject {
    @Published var isStoreKitReady: Bool = false
    @Published var isLoadingProducts: Bool = false
    @Published var productLoadErrorMessage: String? = nil
    @Published var subscriptions: [Product] = []
    @Published var purchasedSubscriptions: [Product] = []
    @Published var activeSubscriptionExpiryByProductID: [String: Date] = [:]
    @Published var isSubscribed: Bool = false
    
    // Error and success states for UI feedback
    @Published var purchaseError: PurchaseError? = nil
    @Published var purchaseSuccessMessage: String? = nil
    @Published var showRestoredAlert: Bool = false
    @Published var restoredMessage: String = ""
    
    
    /// Persistant Flag for Subscriptions.
    @AppStorage("IsUserOwnesSubscription") var IsUserOwnesSubscription: Bool = false
    @AppStorage("is_User_Has_30_DaysPlan_Active") var is_User_Has_30_DaysPlan_Active: Bool = false
    @AppStorage("is_User_Has_90_DaysPlan_Active") var is_User_Has_90_DaysPlan_Active: Bool = false
    @AppStorage("is_User_Has_AnnualPlan_Active") var is_User_Has_AnnualPlan_Active: Bool = false
    
    private let productIDs = [
        "com.whenismyexam.30days",
        "com.whenismyexam.90days",
        "com.whenismyexam.annual"
    ]
    
    private var updates: Task<Void, Never>? = nil
    
    
    // MARK: DI
    private var subscriptionRepos : SubscriptionRepos
    
    
    init(subscriptionRepos : SubscriptionRepos = MockSubscriptionServicesImp()) {
        print(" [StoreKit] Initializing StoreKitManager...")
        self.subscriptionRepos = subscriptionRepos
        // Start listening for transaction updates immediately
        updates = Task(priority: .background) {
            print(" [StoreKit] Transaction.updates listener started")
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    print(" [StoreKit] Transaction update received: \(transaction.productID)")
                    await transaction.finish()
                    await updateSubscriptionStatus()
                }
            }
        }
        
        Task {
            await loadProducts()
            await updateSubscriptionStatus()
            isStoreKitReady = true
            print("[StoreKit] Initialization complete")
        }
    }
    
    deinit {
        updates?.cancel()
    }
    
    /// Fetch your subscription products by Product IDs
    func loadProducts() async {
        print("[StoreKit] Loading products...")
        isLoadingProducts = true
        productLoadErrorMessage = nil
        
        do {
            let storeProducts = try await Product.products(for: productIDs)
            self.subscriptions = storeProducts.sorted(by: { $0.price < $1.price })
            
            if storeProducts.isEmpty {
                productLoadErrorMessage = "No plans available right now. Please try again."
                print(" [StoreKit] Product fetch returned 0 items for IDs: \(productIDs)")
            } else {
                print("✅ [StoreKit] Loaded \(storeProducts.count) products: \(storeProducts.map { $0.id })")
            }
        } catch {
            print(" [StoreKit] Failed to load products: \(error.localizedDescription)")
            self.purchaseError = .loadProductsFailed(error.localizedDescription)
            productLoadErrorMessage = "Unable to load plans. Please check network and try again."
        }
        
        isLoadingProducts = false
        
        // If products loaded after init timing, ensure entitlement state re-syncs.
        if !subscriptions.isEmpty {
            await updateSubscriptionStatus()
        }
    }
    
    /// Check if user currently has entitlement
    func updateSubscriptionStatus() async {
        print("[StoreKit] Checking subscription status...")
        var activeSubscriptions: [Product] = []
        var activeProductIDs = Set<String>()
        var expiryMap: [String: Date] = [:]
        
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                guard transaction.revocationDate == nil else { continue }
                activeProductIDs.insert(transaction.productID)
                if let expiry = transaction.expirationDate {
                    expiryMap[transaction.productID] = expiry
                }
                if let product = subscriptions.first(where: { $0.id == transaction.productID }) {
                    activeSubscriptions.append(product)
                }
            }
        }
        
        purchasedSubscriptions = activeSubscriptions
        activeSubscriptionExpiryByProductID = expiryMap
        isSubscribed = !activeProductIDs.isEmpty
        self.IsUserOwnesSubscription = isSubscribed
        
        is_User_Has_30_DaysPlan_Active = activeProductIDs.contains("com.whenismyexam.30days")
        is_User_Has_90_DaysPlan_Active = activeProductIDs.contains("com.whenismyexam.90days")
        is_User_Has_AnnualPlan_Active = activeProductIDs.contains("com.whenismyexam.annual")
        
        print("[StoreKit] Status: isSubscribed=\(isSubscribed), active=\(Array(activeProductIDs))")
    }
    
    /// Purchase a subscription
    func purchase(_ product: Product) async {
        // Reset previous error states
        self.purchaseError = nil
        self.purchaseSuccessMessage = nil
        
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await updateSubscriptionStatus()
                    
                    // Notify backend via notification if backend has webhook supports.
                    notifyPurchaseCompleted(transaction: transaction, token: verification.jwsRepresentation)
                    
                    await transaction.finish()
                    self.purchaseSuccessMessage = "Welcome to Premium! Your subscription is now active."
                } else {
                    // Verification failed
                    self.purchaseError = .authenticationFailed
                }
            case .userCancelled:
                print("Purchase was cancelled by the user.")
                self.purchaseError = .userCancelled
            case .pending:
                print("Purchase is pending approval.")
                self.purchaseError = .pending
            @unknown default:
                self.purchaseError = .unknown("An unexpected result occurred.")
            }
        } catch {
            print("Purchase failed: \(error)")
            // Handle specific StoreKit errors
            if let storeError = error as? StoreKitError {
                switch storeError {
                case .userCancelled:
                    self.purchaseError = .userCancelled
                case .networkError:
                    self.purchaseError = .networkError
                default:
                    self.purchaseError = .unknown(storeError.localizedDescription)
                }
            } else {
                // Check for network-related errors
                let nsError = error as NSError
                if nsError.domain == NSURLErrorDomain {
                    self.purchaseError = .networkError
                } else {
                    self.purchaseError = .unknown(error.localizedDescription)
                }
            }
        }
    }
    
    /// Restore Purchase
    func restorePurchases() async {
        // Reset previous states
        self.purchaseError = nil
        self.showRestoredAlert = false
        
        do {
            try await AppStore.sync()
            await updateSubscriptionStatus()
            
            if isSubscribed {
                self.restoredMessage = "Your purchases have been restored successfully!"
                self.showRestoredAlert = true
            } else {
                self.restoredMessage = "No previous purchases found to restore."
                self.showRestoredAlert = true
            }
        } catch {
            print("Restore failed: \(error)")
            self.purchaseError = .unknown("Failed to restore purchases. Please try again.")
        }
    }
    
    
    
    
    private func notifyPurchaseCompleted(transaction: StoreKit.Transaction, token: String) {
        let body = NotifyBackendServicesAboutSubscriptionRequestBody(
            subscriptionId: transaction.productID,
            plan: transaction.productID.components(separatedBy: ".").last,
            expireDate: transaction.expirationDate?.description,
            transactionId: String(transaction.id),
            token: token
        )
        
//        NotificationCenter.default.post(name: .userDidPurchasePlanNotification, object: body)
        Task  {
            await self.verifyandUpdateBackend(with: body)
        }
       
    }

    /// Reset Subscription flags when current user logouts.
    func resetSubscriptionFlagsOnLogout () {
        self.isSubscribed = false
        self.IsUserOwnesSubscription = false
        self.is_User_Has_AnnualPlan_Active = false
        self.is_User_Has_30_DaysPlan_Active = false
        self.is_User_Has_90_DaysPlan_Active = false
        self.purchasedSubscriptions = []
        self.activeSubscriptionExpiryByProductID = [:]
    }

}



// MARK: Notify Backend that purchased succuess since backend has Webhook support to lock and unlock the content based on the flag that backend sends now ?
extension  SubscriptionViewModel {
    
    func verifyandUpdateBackend(with purchasedData:NotifyBackendServicesAboutSubscriptionRequestBody) async {
        Task {
            do {
                let response : Bool = try await subscriptionRepos.notifyBackendServicesAboutSubscription(with: purchasedData)
            }catch {
                print("Error in payments : \(error)")
            }
        }
       
    }
    
    func fetchSubscriptionStatus() async {
        Task {
            do {
                let _ : SubscriptionDataDomain = try await subscriptionRepos.fetchSubscriptionStatus()
            }catch {
                print("Error in fetching payment status:\(error)")
            }
        }
    }
    
}
