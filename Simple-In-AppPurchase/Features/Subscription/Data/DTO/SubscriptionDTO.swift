//
//  SubscriptionDTO.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation

struct NotifyBackendServicesAboutSubscriptionRequestBody : Encodable {
    let subscriptionId: String?
    var plan: String?
    let expireDate: String?
    let transactionId: String?
    let token: String?
}

struct UpdateSubscriptionResponse: Codable {
    let code: Int
    let success: Bool
    let message: String
    let subscriptionData: SubscriptionData?

    enum CodingKeys: String, CodingKey {
        case code, success, message
        case subscriptionData = "data"
    }
}

struct SubscriptionData: Codable {
    let subscriptionPlan: String?
    let subscriptionEndDate: String?
    let subscriptionStatus: String?
    let trialStatus: String?
}


extension UpdateSubscriptionResponse {
    
    func toDomain() -> SubscriptionDataDomain {
        let data = subscriptionData
        
        return SubscriptionDataDomain(
            subscriptionPlan: data?.subscriptionPlan ?? "",
            subscriptionEndDate: data?.subscriptionEndDate ?? "",
            subscriptionStatus: data?.subscriptionStatus ?? "inactive",
            trialStatus: data?.trialStatus ?? "none"
        )
    }
}




/*
 {
     "code": 200,
     "success": true,
     "message": "Subscription plan updated successfully",
     "data": {
         "subscriptionPlan": "30-days",
         "subscriptionEndDate": "2026-05-09",
         "subscriptionStatus": "active",
         "trialStatus": "converted"
     },
     "error": null
 }
 */
