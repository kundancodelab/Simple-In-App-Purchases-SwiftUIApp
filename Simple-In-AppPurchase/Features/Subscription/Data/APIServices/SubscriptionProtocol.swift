//
//  SubscriptionProtocol.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation

class  SubscriptionProtocolImp : SubscriptionRepos {
    func notifyBackendServicesAboutSubscription(with purchasedData: NotifyBackendServicesAboutSubscriptionRequestBody) async throws -> Bool {
        return true
    }
    
    func fetchSubscriptionStatus() async throws -> SubscriptionDataDomain {
        let domain = SubscriptionDataDomain(subscriptionPlan: "monthly", subscriptionEndDate: "12-12-12", subscriptionStatus: "active", trialStatus: "active")
        return domain
    }
    
    
}
