//
//  MockSubscriptionServicesImp.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation

class MockSubscriptionServicesImp: SubscriptionRepos {
    
    func notifyBackendServicesAboutSubscription(with purchasedData: NotifyBackendServicesAboutSubscriptionRequestBody) async throws -> Bool {
        // Simulate a small delay as if calling a backend
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s
        // Always succeed in mock
        return true
    }
    
    func fetchSubscriptionStatus() async throws -> SubscriptionDataDomain {
        // Simulate a small delay
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s
        // Return a plausible mock subscription status
        return SubscriptionDataDomain(
            subscriptionPlan: "monthly",
            subscriptionEndDate: "2099-12-31",
            subscriptionStatus: "active",
            trialStatus: "converted"
        )
    }
}
