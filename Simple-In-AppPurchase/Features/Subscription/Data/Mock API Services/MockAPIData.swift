//
//  MockAPIData.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation
enum MockAPIData {
    
    static let mockProudctData: [SubscriptionDM] = [
        SubscriptionDM(productId: "com.whenismyexam.monthly", productName: "Monthly", productPrice: "9.99$"),
        SubscriptionDM(productId: "com.whenismyexam.yearly", productName: "Yearly", productPrice: "99.99$"),
        SubscriptionDM(productId: "com.whenismyexam.threeyear", productName: "Three Year", productPrice: "299.99$")
    ]
}
