//
//  Extension+Notification.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation

extension Foundation.Notification.Name {
    static let subscriptionRequiredNotification =
    Foundation.Notification.Name("subscriptionRequiredNotification")
    static let userDidPurchasePlanNotification =
    Foundation.Notification.Name("userDidPurchasePlanNotification")
    
}

extension Notification.Name {
    static let userDidLogin = Notification.Name("UserDidLogin")
    static let userDidLogout = Notification.Name("UserDidLogout")
}


extension Notification.Name {
    static let showPaywall = Notification.Name("showPaywall")
}
