//
//  SubscriptionRepos.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation

protocol SubscriptionRepos {
    func notifyBackendServicesAboutSubscription(with purchasedData:NotifyBackendServicesAboutSubscriptionRequestBody) async throws -> Bool
    func fetchSubscriptionStatus() async throws  -> SubscriptionDataDomain
}
