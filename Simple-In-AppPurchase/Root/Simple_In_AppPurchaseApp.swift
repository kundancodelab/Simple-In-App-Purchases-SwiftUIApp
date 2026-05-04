//
//  Simple_In_AppPurchaseApp.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import SwiftUI

@main
struct Simple_In_AppPurchaseApp: App {
    @StateObject private var subcriptionVM = SubscriptionViewModel()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(subcriptionVM)
        }
    }
}
